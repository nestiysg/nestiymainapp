import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../theme/app_theme.dart';
import '../../home/controllers/nav_controller.dart';
import '../../finance_items/models/finance_recurring_rule_model.dart';
import '../../finance_items/models/upcoming_occurrence.dart';
import '../models/finance_group_model.dart';
import '../models/finance_group_summary.dart';
import '../models/finance_period.dart';

export '../models/finance_period.dart';

class FinanceController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  final isLoading = false.obs;
  final period = FinancePeriod.monthly.obs;
  final customRange = Rx<DateTimeRange?>(null);
  // Whole-periods offset from the current one (0 = current, -1 = last
  // week/month/year, ...). Ignored for FinancePeriod.custom.
  final periodOffset = 0.obs;
  final groupSummaries = <FinanceGroupSummary>[].obs;
  final recurringRules = <FinanceRecurringRuleModel>[].obs;
  // groupId -> total of that group's real, future-dated financeItems
  // within upcomingCutoff (someone manually pre-logged a transaction
  // ahead of time — distinct from a recurring rule's projection, see
  // _fetchUpcomingRealTotals). Plain field, not Rx: always refreshed
  // in lockstep with groupSummaries within fetchFinanceData, so it's
  // already current by the time that Rx change triggers a rebuild.
  Map<String, double> _upcomingRealTotals = {};

  // Over-budget expenses need attention; income exceeding its target
  // doesn't, so income groups never show up in the alert list.
  List<FinanceGroupSummary> get overLimitSummaries => groupSummaries
      .where((s) => s.isOverLimit && s.group.type == FinanceGroupType.expenses)
      .toList();

  // ── Dashboard summary (derived from groupSummaries — no extra
  // queries; recomputed automatically whenever groupSummaries changes,
  // e.g. on period switch or realtime writes) ──────────────────
  double get totalIncome => groupSummaries
      .where((s) => s.group.type == FinanceGroupType.income)
      .fold(0.0, (total, s) => total + s.spent);

  double get totalExpense => groupSummaries
      .where((s) => s.group.type == FinanceGroupType.expenses)
      .fold(0.0, (total, s) => total + s.spent);

  double get cashflow => totalIncome - totalExpense;

  double get savedPercent =>
      totalIncome > 0 ? (cashflow / totalIncome * 100) : 0;

  // Totals assume a single currency across a user's groups — the same
  // simplification already accepted for per-group badges elsewhere.
  String get summaryCurrency =>
      groupSummaries.isEmpty ? 'USD' : groupSummaries.first.group.currency;

  FinanceGroupSummary? get topExpenseSummary =>
      _topByType(FinanceGroupType.expenses);

  FinanceGroupSummary? get topIncomeSummary =>
      _topByType(FinanceGroupType.income);

  FinanceGroupSummary? _topByType(FinanceGroupType type) {
    final matches = groupSummaries
        .where((s) => s.group.type == type && s.spent > 0)
        .toList();
    if (matches.isEmpty) return null;
    matches.sort((a, b) => b.spent.compareTo(a.spent));
    return matches.first;
  }

  // Adds everything still ahead in the current, still-in-progress
  // period on top of real `spent`: not-yet-occurred recurring cycles
  // (from active financeRecurringRules, see _projectedRemainder) plus
  // real, future-dated financeItems someone already logged ahead of
  // time (see _upcomingRealTotals). A past period or an already-
  // elapsed custom range always returns the real, unprojected spend.
  // Used by the Dashboard's Finances card, and by the Finance tab's
  // income group cards (expense cards compare `spent` against a
  // budget limit instead, where projecting forward wouldn't make
  // sense).
  double projectedSpent(FinanceGroupSummary s) =>
      s.spent +
      _projectedRemainder(s) +
      (_upcomingRealTotals[s.group.id] ?? 0);

  double get projectedTotalIncome => groupSummaries
      .where((s) => s.group.type == FinanceGroupType.income)
      .fold(0.0, (total, s) => total + projectedSpent(s));

  double get projectedTotalExpense => groupSummaries
      .where((s) => s.group.type == FinanceGroupType.expenses)
      .fold(0.0, (total, s) => total + projectedSpent(s));

  double get projectedCashflow => projectedTotalIncome - projectedTotalExpense;

  double get projectedSavedPercent => projectedTotalIncome > 0
      ? (projectedCashflow / projectedTotalIncome * 100)
      : 0;

  FinanceGroupSummary? get projectedTopExpenseSummary =>
      _projectedTopByType(FinanceGroupType.expenses);

  FinanceGroupSummary? get projectedTopIncomeSummary =>
      _projectedTopByType(FinanceGroupType.income);

  FinanceGroupSummary? _projectedTopByType(FinanceGroupType type) {
    final matches = groupSummaries
        .where((s) => s.group.type == type && projectedSpent(s) > 0)
        .toList();
    if (matches.isEmpty) return null;
    matches.sort(
      (a, b) => projectedSpent(b).compareTo(projectedSpent(a)),
    );
    return matches.first;
  }

  /// True when the current view is actually projecting anything ahead
  /// of real spend — a recurring rule's remainder, or a real future-
  /// dated item. Drives the Dashboard's "includes upcoming" caption.
  bool get hasActiveProjection => groupSummaries.any(
    (s) => _projectedRemainder(s) > 0 || (_upcomingRealTotals[s.group.id] ?? 0) > 0,
  );

  double _projectedRemainder(FinanceGroupSummary summary) {
    final periodEnd = upcomingCutoff;
    if (periodEnd == null) return 0;
    if (recurringRules.isEmpty) return 0;

    var remainder = 0.0;
    for (final rule in recurringRules) {
      if (rule.groupId != summary.group.id) continue;
      var next = _firstFutureOccurrence(rule.nextRunDate, rule.frequency);
      while (!next.isAfter(periodEnd)) {
        remainder += rule.amount;
        next = _advanceDate(next, rule.frequency);
      }
    }
    return remainder;
  }

  // A rule's nextRunDate can lag behind "now" if the daily recurring
  // generator (generateRecurringFinanceTransactions) hasn't caught it
  // up yet — e.g. it hasn't run recently, or errored on a prior
  // attempt. Fast-forward past any already-elapsed occurrences rather
  // than treating a rule that's fallen behind as "upcoming": those
  // dates are in the past, not ahead of us.
  DateTime _firstFutureOccurrence(
    DateTime nextRunDate,
    BudgetResetFrequency frequency,
  ) {
    final now = DateTime.now();
    var next = nextRunDate;
    while (!next.isAfter(now)) {
      next = _advanceDate(next, frequency);
    }
    return next;
  }

  // The end of whatever's currently being viewed, ignoring range()'s
  // "to-date" cap at offset 0 — i.e. where an "upcoming" projection
  // should stop. Null when there's nothing left to come: a past
  // period (any offset other than 0), or a custom range that's
  // already fully elapsed. Works across weekly/monthly/yearly/custom
  // alike, not just Yearly — a week or month still has real days left
  // in it just as a year does.
  DateTime? get upcomingCutoff {
    if (period.value == FinancePeriod.custom) {
      final range = customRange.value;
      if (range == null) return null;
      final end = DateTime(
        range.end.year,
        range.end.month,
        range.end.day,
        23,
        59,
        59,
      );
      return end.isAfter(DateTime.now()) ? end : null;
    }
    if (periodOffset.value != 0) return null;
    final (start, _) = period.value.range(offset: periodOffset.value);
    return _periodEnd(period.value, start);
  }

  // The period's actual last day (unlike range()'s offset-0 "now"),
  // mirroring the same formulas range() uses for past periods. Not
  // meaningful for FinancePeriod.custom — upcomingCutoff handles that
  // case itself via customRange before ever reaching here.
  DateTime _periodEnd(FinancePeriod p, DateTime start) {
    switch (p) {
      case FinancePeriod.weekly:
        return start.add(const Duration(days: 6));
      case FinancePeriod.monthly:
        return DateTime(start.year, start.month + 1, 0);
      case FinancePeriod.yearly:
        return DateTime(start.year, 12, 31);
      case FinancePeriod.custom:
        return start;
    }
  }

  // Every future occurrence of one group's active recurring rules
  // between now and upcomingCutoff — powers the Finance tab's group
  // page "Upcoming" section, across whichever period is selected.
  List<UpcomingOccurrence> upcomingOccurrencesForGroup(String groupId) {
    final periodEnd = upcomingCutoff;
    if (periodEnd == null) return [];

    final occurrences = <UpcomingOccurrence>[];
    for (final rule in recurringRules) {
      if (rule.groupId != groupId || !rule.active) continue;
      var next = _firstFutureOccurrence(rule.nextRunDate, rule.frequency);
      while (!next.isAfter(periodEnd)) {
        occurrences.add(
          UpcomingOccurrence(
            date: next,
            amount: rule.amount,
            currency: rule.currency,
            frequency: rule.frequency,
            note: rule.note,
          ),
        );
        next = _advanceDate(next, rule.frequency);
      }
    }

    occurrences.sort((a, b) => a.date.compareTo(b.date));
    return occurrences;
  }

  DateTime _advanceDate(DateTime base, BudgetResetFrequency frequency) {
    switch (frequency) {
      case BudgetResetFrequency.daily:
        return base.add(const Duration(days: 1));
      case BudgetResetFrequency.weekly:
        return base.add(const Duration(days: 7));
      case BudgetResetFrequency.monthly:
        return DateTime(base.year, base.month + 1, base.day);
      case BudgetResetFrequency.yearly:
        return DateTime(base.year + 1, base.month, base.day);
    }
  }

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _groupsRef =>
      _firestore.collection('users').doc(_uid).collection('financeGroups');

  CollectionReference<Map<String, dynamic>> get _itemsRef =>
      _firestore.collection('users').doc(_uid).collection('financeItems');

  CollectionReference<Map<String, dynamic>> get _rulesRef => _firestore
      .collection('users')
      .doc(_uid)
      .collection('financeRecurringRules');

  late final Worker _navWorker;
  late final Worker _dataChangeWorker;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _groupsSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _itemsSubscription;
  Timer? _refreshDebounce;

  @override
  void onInit() {
    super.onInit();
    fetchFinanceData();
    _attachRealtimeListeners();

    // Refresh when the Finance tab (index 2) is selected.
    final navController = Get.find<NavController>();
    _navWorker = ever(navController.currentIndex, (index) {
      if (index == 2) fetchFinanceData();
    });

    // Refresh when data changes (groups/items added, updated, deleted).
    final dataChangeService = Get.find<DataChangeService>();
    _dataChangeWorker = ever(dataChangeService.dataChanged, (_) {
      fetchFinanceData();
    });
  }

  @override
  void onClose() {
    _navWorker.dispose();
    _dataChangeWorker.dispose();
    _groupsSubscription?.cancel();
    _itemsSubscription?.cancel();
    _refreshDebounce?.cancel();
    super.onClose();
  }

  void _attachRealtimeListeners() {
    if (_uid == null) return;

    _groupsSubscription = _groupsRef
        .where('isActive', isEqualTo: true)
        .limit(1)
        .snapshots()
        .listen((_) => _scheduleRefresh());

    _itemsSubscription = _itemsRef
        .where('isActive', isEqualTo: true)
        .limit(1)
        .snapshots()
        .listen((_) => _scheduleRefresh());
  }

  void _scheduleRefresh() {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(
      const Duration(milliseconds: 500),
      fetchFinanceData,
    );
  }

  Future<void> selectPeriod(
    FinancePeriod value, {
    BuildContext? context,
  }) async {
    if (value == FinancePeriod.custom) {
      if (context == null) return;
      final now = DateTime.now();
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(now.year - 5),
        lastDate: now,
        initialDateRange:
            customRange.value ??
            DateTimeRange(
              start: now.subtract(const Duration(days: 7)),
              end: now,
            ),
        // Force the picker's selected-range highlight to the app's
        // primary green. colorScheme.primary covers the selected-day
        // circles; the connecting range band is a separate property
        // (DatePickerThemeData.rangeSelectionBackgroundColor) — without
        // overriding both, the band falls back to the theme's default
        // (red) accent.
        builder: (dialogContext, child) {
          final theme = Theme.of(dialogContext);
          return Theme(
            data: theme.copyWith(
              colorScheme: theme.colorScheme.copyWith(
                primary: AppTheme.primaryColor,
                onPrimary: AppTheme.white,
              ),
              datePickerTheme: theme.datePickerTheme.copyWith(
                rangeSelectionBackgroundColor: AppTheme.primaryColor.withValues(
                  alpha: 0.15,
                ),
              ),
            ),
            child: child!,
          );
        },
      );
      // User cancelled the picker — leave the current period untouched.
      if (picked == null) return;
      customRange.value = picked;
    }
    if (value != period.value) {
      periodOffset.value = 0;
    }
    period.value = value;
    await fetchFinanceData();
  }

  void previousPeriod() {
    periodOffset.value -= 1;
    fetchFinanceData();
  }

  void nextPeriod() {
    if (periodOffset.value >= 0) return;
    periodOffset.value += 1;
    fetchFinanceData();
  }

  Future<void> fetchFinanceData() async {
    if (_uid == null) return;

    try {
      isLoading.value = true;

      final snapshot = await _groupsRef
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .get();

      final groups = snapshot.docs
          .map((doc) => FinanceGroupModel.fromMap(doc.id, doc.data()))
          .toList()
        ..sort(_compareGroupOrder);

      if (groups.isEmpty) {
        groupSummaries.clear();
        recurringRules.clear();
        _upcomingRealTotals = {};
        return;
      }

      final (start, end) = period.value.range(
        customRange: customRange.value,
        offset: periodOffset.value,
      );
      final rangeDays = end.difference(start).inDays + 1;
      final results = await Future.wait([
        Future.wait(groups.map((group) => _fetchSpent(group.id, start, end))),
        _rulesRef.where('active', isEqualTo: true).get(),
        _fetchUpcomingRealTotals(upcomingCutoff),
      ]);
      final spentList = results[0] as List<double>;
      final rulesSnapshot = results[1] as QuerySnapshot<Map<String, dynamic>>;
      final upcomingRealTotals = results[2] as Map<String, double>;

      recurringRules.assignAll(
        rulesSnapshot.docs
            .map((d) => FinanceRecurringRuleModel.fromMap(d.id, d.data()))
            .toList(),
      );
      _upcomingRealTotals = upcomingRealTotals;

      groupSummaries.assignAll([
        for (var i = 0; i < groups.length; i++)
          FinanceGroupSummary(
            group: groups[i],
            spent: spentList[i],
            scaledLimit: groups[i].scaledLimitAmount(
              period: period.value,
              rangeDays: rangeDays,
              periodStart: start,
            ),
          ),
      ]);
    } catch (e) {
      customSnackBar(
        text: 'Failed to load finance data.',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // User-chosen order first (see reorderGroups); groups never
  // reordered fall after those, by name — the order they had before
  // reordering existed.
  static int _compareGroupOrder(FinanceGroupModel a, FinanceGroupModel b) {
    final aOrder = a.sortOrder;
    final bOrder = b.sortOrder;
    if (aOrder != null && bOrder != null && aOrder != bOrder) {
      return aOrder.compareTo(bOrder);
    }
    if (aOrder != null && bOrder == null) return -1;
    if (aOrder == null && bOrder != null) return 1;
    return a.name.compareTo(b.name);
  }

  /// Moves a group card on the Finance tab (long-press and drag) and
  /// saves the new order as each group's `sortOrder`. The list updates
  /// immediately; if the save fails it snaps back.
  Future<void> reorderGroups(int oldIndex, int newIndex) async {
    if (_uid == null) return;
    // ReorderableListView reports newIndex as if the item were still in
    // its old slot, so moving down overshoots by one.
    if (newIndex > oldIndex) newIndex -= 1;
    if (newIndex == oldIndex) return;

    final previous = [...groupSummaries];
    final reordered = [...groupSummaries];
    reordered.insert(newIndex, reordered.removeAt(oldIndex));
    groupSummaries.assignAll(reordered);

    try {
      final batch = _firestore.batch();
      for (var i = 0; i < reordered.length; i++) {
        batch.update(_groupsRef.doc(reordered[i].group.id), {'sortOrder': i});
      }
      await batch.commit();
    } catch (_) {
      groupSummaries.assignAll(previous);
      customSnackBar(
        text: 'Failed to save group order. Please try again.',
        type: SnackBarType.error,
      );
    }
  }

  Future<double> _fetchSpent(
    String groupId,
    DateTime start,
    DateTime end,
  ) async {
    try {
      final aggregate = await _itemsRef
          .where('groupId', isEqualTo: groupId)
          .where('isActive', isEqualTo: true)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
          .aggregate(sum('amount'))
          .get();
      return aggregate.getSum('amount') ?? 0;
    } catch (e) {
      // Non-fatal (falls back to 0 spent) but worth surfacing — a
      // missing composite index fails silently otherwise.
      debugPrint('FinanceController._fetchSpent failed: $e');
      return 0;
    }
  }

  // Real, future-dated financeItems across all groups within
  // upcomingCutoff, summed per groupId in one query rather than one
  // per group — someone pre-logging a transaction ahead of time isn't
  // reflected in _fetchSpent (bounded "to-date") or recurringRules
  // (that's projection from a rule, not a real doc), so projectedSpent
  // needs this on top of both.
  Future<Map<String, double>> _fetchUpcomingRealTotals(
    DateTime? cutoff,
  ) async {
    if (cutoff == null) return {};

    try {
      final now = DateTime.now();
      final snapshot = await _itemsRef
          .where('isActive', isEqualTo: true)
          .where('date', isGreaterThan: Timestamp.fromDate(now))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(cutoff))
          .get();

      final totals = <String, double>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final groupId = data['groupId'] as String?;
        if (groupId == null) continue;
        final amount = (data['amount'] as num?)?.toDouble() ?? 0;
        totals[groupId] = (totals[groupId] ?? 0) + amount;
      }
      return totals;
    } catch (e) {
      // Non-fatal (falls back to no upcoming total) but worth
      // surfacing — this query has no `groupId` filter (it spans all
      // groups at once), so it needs its own composite index
      // (isActive + date) separate from the other financeItems
      // indexes, which all key off groupId first. A missing index
      // fails silently otherwise.
      debugPrint('FinanceController._fetchUpcomingRealTotals failed: $e');
      return {};
    }
  }

  /// Stops the rule (Recurring Rules page) — deactivates it rather
  /// than deleting the doc, same as the other two "stop recurring"
  /// paths elsewhere (the transaction delete dialog's "This & All
  /// Future" option, and turning the Recurring toggle off when
  /// editing a transaction). Every transaction it already generated —
  /// past or upcoming — is left untouched either way.
  Future<void> deactivateRecurringRule(FinanceRecurringRuleModel rule) async {
    try {
      await _rulesRef.doc(rule.id).update({
        'active': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      recurringRules.removeWhere((r) => r.id == rule.id);
      customSnackBar(text: 'Recurring rule stopped.');
      Get.find<DataChangeService>().notifyDataChanged();
    } catch (_) {
      customSnackBar(
        text: 'Failed to stop recurring rule.',
        type: SnackBarType.error,
      );
    }
  }

  /// Updates amount/note/frequency on the rule template (Recurring
  /// Rules page "Edit"). Group/type/currency are intentionally not
  /// editable here — reassigning those is a bigger structural change
  /// than a quick edit; stop this rule and create a new one in the
  /// right group instead.
  ///
  /// If the frequency actually changed, nextRunDate is recomputed
  /// from today under the new interval (e.g. switching to Monthly
  /// means "next one is a month from now") — the old date was scoped
  /// to the old cadence, so keeping it as-is would either fire on the
  /// wrong schedule or combine both intervals oddly. An amount/note-
  /// only edit leaves nextRunDate untouched.
  Future<void> updateRecurringRule(
    FinanceRecurringRuleModel rule, {
    required double amount,
    required String? note,
    required BudgetResetFrequency frequency,
  }) async {
    try {
      final noteLowercase = (note ?? '').toLowerCase();
      final nextRunDate = frequency == rule.frequency
          ? rule.nextRunDate
          : _advanceDate(DateTime.now(), frequency);

      await _rulesRef.doc(rule.id).update({
        'amount': amount,
        'note': note,
        'noteLowercase': noteLowercase,
        'frequency': frequency.name,
        'nextRunDate': Timestamp.fromDate(nextRunDate),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final index = recurringRules.indexWhere((r) => r.id == rule.id);
      if (index != -1) {
        final updatedRules = [...recurringRules];
        updatedRules[index] = FinanceRecurringRuleModel(
          id: rule.id,
          groupId: rule.groupId,
          groupCode: rule.groupCode,
          groupName: rule.groupName,
          type: rule.type,
          currency: rule.currency,
          amount: amount,
          note: note,
          noteLowercase: noteLowercase,
          frequency: frequency,
          nextRunDate: nextRunDate,
          active: rule.active,
          endDate: rule.endDate,
          createdAt: rule.createdAt,
          updatedAt: DateTime.now(),
        );
        recurringRules.assignAll(updatedRules);
      }

      _catchUpRecurringRule(rule.id);
      customSnackBar(text: 'Recurring rule updated.');
      Get.find<DataChangeService>().notifyDataChanged();
    } catch (_) {
      customSnackBar(
        text: 'Failed to update recurring rule.',
        type: SnackBarType.error,
      );
    }
  }

  // Best-effort: clears this rule's backlog immediately instead of
  // waiting up to 24h for the next generateRecurringFinanceTransactions
  // run. Fire-and-forget — the daily cron still catches up anything
  // this misses, so a failure here shouldn't surface as an error for
  // an edit that already succeeded.
  void _catchUpRecurringRule(String ruleId) {
    unawaited(_callCatchUpRecurringRule(ruleId));
  }

  Future<void> _callCatchUpRecurringRule(String ruleId) async {
    try {
      await FirebaseFunctions.instance
          .httpsCallable('catchUpRecurringRule')
          .call({'ruleId': ruleId});
    } catch (_) {
      // Best-effort — the daily cron still catches up anything this misses.
    }
  }

  /// Deletes the group and every transaction that belongs to it
  /// (plus their attached bill images, best-effort).
  Future<void> deleteGroup(FinanceGroupModel group) async {
    if (_uid == null) return;

    try {
      final itemsSnapshot = await _itemsRef
          .where('groupId', isEqualTo: group.id)
          .get();
      final rulesSnapshot = await _rulesRef
          .where('groupId', isEqualTo: group.id)
          .get();

      for (final doc in itemsSnapshot.docs) {
        final billUrl = doc.data()['billUrl'] as String?;
        if (billUrl != null && billUrl.isNotEmpty) {
          unawaited(_deleteBillImage(billUrl));
        }
      }

      // Firestore batches cap at 500 writes — chunk defensively in
      // case a group has an unusually large transaction history.
      final docsToDelete = [
        ...itemsSnapshot.docs.map((d) => d.reference),
        ...rulesSnapshot.docs.map((d) => d.reference),
      ];
      const chunkSize = 450;
      for (var i = 0; i < docsToDelete.length; i += chunkSize) {
        final batch = _firestore.batch();
        final end = (i + chunkSize < docsToDelete.length)
            ? i + chunkSize
            : docsToDelete.length;
        for (final ref in docsToDelete.sublist(i, end)) {
          batch.delete(ref);
        }
        if (i == 0) batch.delete(_groupsRef.doc(group.id));
        await batch.commit();
      }
      if (docsToDelete.isEmpty) {
        await _groupsRef.doc(group.id).delete();
      }

      groupSummaries.removeWhere((s) => s.group.id == group.id);

      customSnackBar(text: 'Group deleted successfully.');
      Get.find<DataChangeService>().notifyDataChanged();
    } catch (_) {
      customSnackBar(
        text: 'Failed to delete group. Please try again.',
        type: SnackBarType.error,
      );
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
