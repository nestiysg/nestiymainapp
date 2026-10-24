import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/finance_api.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../finance/controllers/finance_controller.dart';
import '../../finance/models/finance_group_model.dart';
import '../models/finance_item_model.dart';
import '../models/upcoming_entry.dart';
import '../models/upcoming_occurrence.dart';

enum _SearchField { note, code }

class FinanceItemsController extends GetxController {
  final _api = FinanceApi();

  // ── Pagination ──────────────────────────────────────────────
  static const int pageSize = 30;
  int _offset = 0;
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

  @override
  void onInit() {
    super.onInit();
    groupId = Get.parameters['groupId'] ?? '';
    groupName = Uri.decodeComponent(Get.parameters['groupName'] ?? 'Group');

    if (groupId.isEmpty) {
      customSnackBar(text: 'This group could not be opened.', type: SnackBarType.error);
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
    if (groupId.isEmpty) return;

    try {
      isLoadingSummary.value = true;

      final (start, end) = _selectedRange;
      final results = await Future.wait([
        _api.groups(),
        _api.items(groupId: groupId, start: start, end: end, limit: 1),
      ]);
      final groups = results[0] as List<FinanceGroupModel>;
      final page = results[1] as FinanceItemsPage;

      final match = groups.where((g) => g.id == groupId);
      if (match.isNotEmpty) group.value = match.first;
      periodSpent.value = page.total;
      periodCount.value = page.count;
    } catch (_) {
      // Keep previous values if the summary fails to load.
    } finally {
      isLoadingSummary.value = false;
    }
  }

  // Real financeItems dated after now, up through upcomingCutoff —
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
    if (groupId.isEmpty || financeController == null) {
      upcomingItems.clear();
      return;
    }
    final cutoff = financeController.upcomingCutoff;
    if (cutoff == null) {
      upcomingItems.clear();
      return;
    }

    try {
      upcomingItems.assignAll(
        await _api.upcoming(groupId: groupId, until: cutoff),
      );
    } catch (_) {
      // Keep previous values if this fails to load.
    }
  }

  Future<void> fetchItems({bool refresh = true}) async {
    if (groupId.isEmpty) return;

    try {
      if (refresh) {
        isLoading.value = true;
        _offset = 0;
        hasMore.value = true;
        items.clear();
      }

      // An active search spans all time rather than just the selected
      // period (same as before nestiy.com).
      final searching = _activeSearchTerm.isNotEmpty;
      final (start, end) = _selectedRange;
      final page = await _api.items(
        groupId: groupId,
        start: searching ? null : start,
        end: searching ? null : end,
        q: _activeSearchTerm,
        byCode: _activeSearchField == _SearchField.code,
        offset: _offset,
        limit: pageSize,
      );
      final fetched = page.items;

      if (refresh) {
        items.assignAll(fetched);
      } else {
        items.addAll(fetched);
      }
      _offset += fetched.length;

      hasMore.value = fetched.length == pageSize;
    } catch (e) {
      debugPrint('Error fetching items: $e');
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

  // [stopRecurring] additionally stops the underlying recurring rule
  // (if any) so no further occurrences get generated — every
  // past-generated transaction is left exactly as it is either way;
  // only future generation is affected. nestiy.com also removes the
  // bill photo.
  Future<void> deleteItem(FinanceItemModel item, {bool stopRecurring = false}) async {
    try {
      await _api.deleteItem(
        item.id,
        stopRecurring: stopRecurring && item.recurringRuleId != null,
      );
      items.removeWhere((i) => i.id == item.id);
      upcomingItems.removeWhere((i) => i.id == item.id);

      customSnackBar(text: 'Item deleted successfully.');
      await fetchGroupSummary();

      Get.find<DataChangeService>().notifyDataChanged();
    } catch (_) {
      customSnackBar(text: 'Failed to delete item.', type: SnackBarType.error);
    }
  }
}
