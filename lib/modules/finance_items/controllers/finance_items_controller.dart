import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/constants/app_constants.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../finance/controllers/finance_controller.dart';
import '../../finance/models/finance_group_model.dart';
import '../models/finance_item_model.dart';
import '../models/upcoming_entry.dart';
import '../models/upcoming_occurrence.dart';

enum _SearchField { note, code }

class FinanceItemsController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  // ── Pagination ──────────────────────────────────────────────
  static const int pageSize = 15;
  DocumentSnapshot<Map<String, dynamic>>? _lastDoc;
  String _activeSearchTerm = '';
  _SearchField _activeSearchField = _SearchField.note;
  final hasMore = true.obs;
  final isLoadingMore = false.obs;

  // ── State ────────────────────────────────────────────────────
  final isLoading = false.obs;
  final isLoadingSummary = false.obs;
  final items = <FinanceItemModel>[].obs;
  final searchQuery = ''.obs;

  final group = Rxn<FinanceGroupModel>();
  final periodSpent = 0.0.obs;
  final periodCount = 0.obs;
  // Real, future-dated financeItems for this group — distinct from
  // `items`, which is bounded to the selected period's "to-date" range
  // and so never includes anything dated after today. See
  // fetchUpcomingItems.
  final upcomingItems = <FinanceItemModel>[].obs;

  // ── Controllers ──────────────────────────────────────────────
  final searchController = TextEditingController();

  // ── Route parameters ─────────────────────────────────────────
  late String groupId;
  late String groupName;

  Worker? _periodWorker;
  Worker? _customRangeWorker;
  Worker? _periodOffsetWorker;

  // The date range (and item list) follow the period selected on the
  // main Finance page, kept alive as a singleton by HomeBinding.
  FinanceController? get _financeController =>
      Get.isRegistered<FinanceController>()
      ? Get.find<FinanceController>()
      : null;

  FinancePeriod get selectedPeriod =>
      _financeController?.period.value ?? FinancePeriod.monthly;

  (DateTime, DateTime) get _selectedRange => selectedPeriod.range(
    customRange: _financeController?.customRange.value,
    offset: _financeController?.periodOffset.value ?? 0,
  );

  // group.limitAmount rescaled to the currently-selected reporting
  // period, same logic FinanceController uses for the group cards.
  double scaledLimit(FinanceGroupModel g) {
    final (start, end) = _selectedRange;
    final rangeDays = end.difference(start).inDays + 1;
    return g.scaledLimitAmount(
      period: selectedPeriod,
      rangeDays: rangeDays,
      periodStart: start,
    );
  }

  // This group's not-yet-occurred recurring transactions for the rest
  // of the currently-selected period — empty when viewing a past
  // period or an already-elapsed custom range (see
  // FinanceController.upcomingOccurrencesForGroup / upcomingCutoff).
  List<UpcomingOccurrence> get upcomingOccurrences {
    final currentGroup = group.value;
    final financeController = _financeController;
    if (currentGroup == null || financeController == null) return [];
    return financeController.upcomingOccurrencesForGroup(currentGroup.id);
  }

  // Real future-dated items and projected recurring occurrences,
  // merged and sorted by date — everything the "Upcoming" section
  // renders. Real items stay editable/deletable (they have a doc);
  // occurrences are view-only.
  List<UpcomingEntry> get upcomingEntries {
    final entries = <UpcomingEntry>[
      for (final item in upcomingItems) UpcomingEntryItem(item),
      for (final occurrence in upcomingOccurrences)
        UpcomingEntryOccurrence(occurrence),
    ];
    entries.sort((a, b) => a.date.compareTo(b.date));
    return entries;
  }

  // Total of everything upcoming (real + projected) — folded into the
  // budget banner so it warns about a budget headed over, not just one
  // that's already over.
  double get upcomingTotal =>
      upcomingItems.fold(0.0, (total, item) => total + item.amount) +
      upcomingOccurrences.fold(0.0, (total, o) => total + o.amount);

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _groupsRef => _firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection('financeGroups');

  CollectionReference<Map<String, dynamic>> get _itemsRef => _firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection('financeItems');

  CollectionReference<Map<String, dynamic>> get _rulesRef => _firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection('financeRecurringRules');

  @override
  void onInit() {
    super.onInit();
    groupId = Get.parameters['groupId'] ?? '';
    groupName = Uri.decodeComponent(Get.parameters['groupName'] ?? 'Group');

    if (groupId.isEmpty) {
      customSnackBar(text: 'Group ID not found', type: SnackBarType.error);
      Get.back();
      return;
    }

    fetchGroupSummary();
    fetchItems();
    fetchUpcomingItems();

    // Re-fetch whenever the period selected on the main Finance page
    // changes, so this page always reflects the same range.
    final financeController = _financeController;
    if (financeController != null) {
      _periodWorker = ever(financeController.period, (_) => refresh());
      _customRangeWorker = ever(
        financeController.customRange,
        (_) => refresh(),
      );
      _periodOffsetWorker = ever(
        financeController.periodOffset,
        (_) => refresh(),
      );
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    _periodWorker?.dispose();
    _periodOffsetWorker?.dispose();
    _customRangeWorker?.dispose();
    super.onClose();
  }

  Future<void> fetchGroupSummary() async {
    if (_uid == null || groupId.isEmpty) return;

    try {
      isLoadingSummary.value = true;

      final doc = await _groupsRef.doc(groupId).get();
      if (doc.exists && doc.data() != null) {
        group.value = FinanceGroupModel.fromMap(doc.id, doc.data()!);
      }

      final (start, end) = _selectedRange;

      final aggregate = await _itemsRef
          .where('groupId', isEqualTo: groupId)
          .where('isActive', isEqualTo: true)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
          .aggregate(sum('amount'), count())
          .get();
      periodSpent.value = aggregate.getSum('amount') ?? 0;
      periodCount.value = aggregate.count ?? 0;
    } catch (_) {
      // Keep previous values if the summary fails to load.
    } finally {
      isLoadingSummary.value = false;
    }
  }

  // Real financeItems dated after today, up through upcomingCutoff —
  // the counterpart to upcomingOccurrences, but for one-off
  // transactions someone has already logged ahead of time rather than
  // projected from a recurring rule. `items`/fetchItems can't surface
  // these itself: the selected period's range is always "to-date"
  // (see FinancePeriod.range), so a future date never falls inside
  // it. Same gating as upcomingOccurrences — works for whichever
  // period is selected (weekly/monthly/yearly/custom), as long as
  // it's the current, still-in-progress one.
  Future<void> fetchUpcomingItems() async {
    final financeController = _financeController;
    if (_uid == null || groupId.isEmpty || financeController == null) {
      upcomingItems.clear();
      return;
    }
    final cutoff = financeController.upcomingCutoff;
    if (cutoff == null) {
      upcomingItems.clear();
      return;
    }

    try {
      final now = DateTime.now();

      final snapshot = await _itemsRef
          .where('groupId', isEqualTo: groupId)
          .where('isActive', isEqualTo: true)
          .where('date', isGreaterThan: Timestamp.fromDate(now))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(cutoff))
          .orderBy('date')
          .get();

      upcomingItems.assignAll(
        snapshot.docs
            .map((doc) => FinanceItemModel.fromMap(doc.id, doc.data()))
            .toList(),
      );
    } catch (_) {
      // Keep previous values if this fails to load.
    }
  }

  Future<void> fetchItems({bool refresh = true}) async {
    if (_uid == null || groupId.isEmpty) return;

    try {
      if (refresh) {
        isLoading.value = true;
        _lastDoc = null;
        hasMore.value = true;
        items.clear();
      }

      Query<Map<String, dynamic>> query = _itemsRef
          .where('groupId', isEqualTo: groupId)
          .where('isActive', isEqualTo: true);

      if (_activeSearchTerm.isNotEmpty) {
        // Firestore only allows a range filter on one field per query —
        // an active search's prefix range on noteLowercase/itemCode
        // takes precedence, so search results span all time rather
        // than just the selected period.
        if (_activeSearchField == _SearchField.note) {
          query = query
              .orderBy('noteLowercase')
              .startAt([_activeSearchTerm])
              .endAt(['$_activeSearchTerm']);
        } else {
          query = query
              .orderBy('itemCode')
              .startAt([_activeSearchTerm.toUpperCase()])
              .endAt(['${_activeSearchTerm.toUpperCase()}']);
        }
      } else {
        final (start, end) = _selectedRange;
        query = query
            .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
            .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
            .orderBy('date', descending: true);
      }

      if (_lastDoc != null) {
        query = query.startAfterDocument(_lastDoc!);
      }

      final snapshot = await query.limit(pageSize).get();

      final fetched = snapshot.docs
          .map((doc) => FinanceItemModel.fromMap(doc.id, doc.data()))
          .toList();

      if (refresh) {
        items.assignAll(fetched);
      } else {
        items.addAll(fetched);
      }

      if (snapshot.docs.isNotEmpty) {
        _lastDoc = snapshot.docs.last;
      }

      hasMore.value = fetched.length == pageSize;
    } catch (e) {
      print('Error fetching items: $e');
      customSnackBar(text: 'Failed to load items', type: SnackBarType.error);
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchTap() {
    final raw = searchController.text.trim();
    final normalized = raw.toLowerCase();

    searchQuery.value = normalized;
    _activeSearchTerm = normalized;
    _activeSearchField = _detectSearchField(raw);

    fetchItems(refresh: true);
  }

  void onClearSearch() {
    searchController.clear();
    searchQuery.value = '';
    _activeSearchTerm = '';
    _activeSearchField = _SearchField.note;
    fetchItems(refresh: true);
  }

  _SearchField _detectSearchField(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return _SearchField.note;

    final looksLikeCode =
        trimmed.startsWith('#') ||
        trimmed.toUpperCase().startsWith('FTX-') ||
        trimmed.contains('-');

    return looksLikeCode ? _SearchField.code : _SearchField.note;
  }

  Future<void> loadMore() async {
    if (!hasMore.value || isLoadingMore.value) return;

    isLoadingMore.value = true;
    try {
      await fetchItems(refresh: false);
    } finally {
      isLoadingMore.value = false;
    }
  }

  @override
  Future<void> refresh() async {
    await Future.wait([
      fetchItems(refresh: true),
      fetchGroupSummary(),
      fetchUpcomingItems(),
    ]);
  }

  void onEditGroupTap() {
    final currentGroup = group.value;
    if (currentGroup == null) return;

    Get.toNamed(Routes.CREATE_FINANCE_GROUP, arguments: currentGroup)?.then((
      result,
    ) {
      if (result == true) {
        fetchGroupSummary();
      }
    });
  }

  void onAddItemTap() {
    Get.toNamed(
      Routes.ADD_FINANCE_ITEM,
      arguments: {
        'groupId': groupId,
        if (group.value != null) 'type': group.value!.type,
      },
    )?.then((result) {
      if (result == true) {
        fetchItems(refresh: true);
        fetchGroupSummary();
        fetchUpcomingItems();
      }
    });
  }

  void onItemTap(FinanceItemModel item) {
    Get.toNamed(Routes.ADD_FINANCE_ITEM, arguments: item)?.then((result) {
      if (result == true) {
        fetchItems(refresh: true);
        fetchGroupSummary();
        fetchUpcomingItems();
      }
    });
  }

  // [stopRecurring] additionally deactivates the underlying recurring
  // rule (if any) so no further occurrences get generated — this
  // transaction and every past-generated one are left exactly as they
  // are either way; only future generation is affected.
  Future<void> deleteItem(FinanceItemModel item, {bool stopRecurring = false}) async {
    try {
      await _itemsRef.doc(item.id).delete();
      items.removeWhere((i) => i.id == item.id);
      upcomingItems.removeWhere((i) => i.id == item.id);

      if (stopRecurring && item.recurringRuleId != null) {
        try {
          await _rulesRef.doc(item.recurringRuleId).update({
            'active': false,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } catch (_) {
          // Rule was already deleted (e.g. from the Recurring Rules
          // page) — nothing left to deactivate. Don't let this fail
          // the item deletion that already succeeded above.
        }
      }

      final billUrl = item.billUrl;
      if (billUrl != null && billUrl.isNotEmpty) {
        unawaited(_deleteBillImage(billUrl));
      }

      customSnackBar(text: 'Item deleted successfully.');
      await fetchGroupSummary();

      Get.find<DataChangeService>().notifyDataChanged();
    } catch (_) {
      customSnackBar(text: 'Failed to delete item.', type: SnackBarType.error);
    }
  }

  Future<void> _deleteBillImage(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {
      // Non-fatal: orphaned object can be cleaned up later.
    }
  }
}
