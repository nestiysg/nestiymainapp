import 'package:cloud_firestore/cloud_firestore.dart';

import 'finance_period.dart';

enum FinanceGroupType {
  expenses,
  income;

  static FinanceGroupType fromName(String? name) => values.firstWhere(
    (t) => t.name == name,
    orElse: () => FinanceGroupType.expenses,
  );
}

enum BudgetResetFrequency {
  daily,
  weekly,
  monthly,
  yearly;

  static BudgetResetFrequency fromName(String? name) => values.firstWhere(
    (r) => r.name == name,
    orElse: () => BudgetResetFrequency.monthly,
  );
}

// Simple whole-number multipliers between reset cadences — not derived
// from exact day counts (e.g. weekly→monthly is a flat x4, not 30/7),
// matching how budgets are colloquially talked about ("$100/week" ≈
// "$400/month").
const Map<BudgetResetFrequency, Map<BudgetResetFrequency, double>>
_kFrequencyMultipliers = {
  BudgetResetFrequency.daily: {
    BudgetResetFrequency.daily: 1,
    BudgetResetFrequency.weekly: 7,
    BudgetResetFrequency.monthly: 30,
    BudgetResetFrequency.yearly: 365,
  },
  BudgetResetFrequency.weekly: {
    BudgetResetFrequency.daily: 1 / 7,
    BudgetResetFrequency.weekly: 1,
    BudgetResetFrequency.monthly: 4,
    BudgetResetFrequency.yearly: 52,
  },
  BudgetResetFrequency.monthly: {
    BudgetResetFrequency.daily: 1 / 30,
    BudgetResetFrequency.weekly: 1 / 4,
    BudgetResetFrequency.monthly: 1,
    BudgetResetFrequency.yearly: 12,
  },
  BudgetResetFrequency.yearly: {
    BudgetResetFrequency.daily: 1 / 365,
    BudgetResetFrequency.weekly: 1 / 52,
    BudgetResetFrequency.monthly: 1 / 12,
    BudgetResetFrequency.yearly: 1,
  },
};

extension BudgetResetFrequencyScaling on BudgetResetFrequency {
  /// Multiplier to convert an amount set at this cadence into the
  /// equivalent amount at [target]'s cadence (e.g. weekly.multiplierTo
  /// (monthly) == 4).
  double multiplierTo(BudgetResetFrequency target) =>
      _kFrequencyMultipliers[this]![target]!;
}

class FinanceGroupModel {
  final String id; // Firestore document ID
  final String groupCode; // e.g. "NST-8829-XJ"
  final String name;
  final FinanceGroupType type;
  final String currency;
  final double limitAmount;
  final BudgetResetFrequency resetFrequency;
  final String? iconId; // FinanceCategory.id
  // User-chosen position on the Finance tab (drag to reorder). Null for
  // groups never reordered — those sort after ordered ones, by name.
  // Written only by FinanceController.reorderGroups, never by toMap(),
  // so editing a group keeps its place.
  final int? sortOrder;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FinanceGroupModel({
    required this.id,
    required this.groupCode,
    required this.name,
    required this.type,
    required this.currency,
    required this.limitAmount,
    required this.resetFrequency,
    this.iconId,
    this.sortOrder,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
    'groupCode': groupCode,
    'name': name,
    'nameLowercase': name.toLowerCase(),
    'type': type.name,
    'currency': currency,
    'limitAmount': limitAmount,
    'resetFrequency': resetFrequency.name,
    'iconId': iconId,
    'isActive': isActive,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory FinanceGroupModel.fromMap(String id, Map<String, dynamic> map) =>
      FinanceGroupModel(
        id: id,
        groupCode: map['groupCode'] as String,
        name: map['name'] as String,
        type: FinanceGroupType.fromName(map['type'] as String?),
        currency: map['currency'] as String? ?? 'USD',
        limitAmount: (map['limitAmount'] as num?)?.toDouble() ?? 0,
        resetFrequency: BudgetResetFrequency.fromName(
          map['resetFrequency'] as String?,
        ),
        iconId: map['iconId'] as String?,
        sortOrder: (map['sortOrder'] as num?)?.toInt(),
        isActive: map['isActive'] as bool? ?? true,
        createdAt: (map['createdAt'] as Timestamp).toDate(),
        updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      );

  /// [limitAmount] rescaled from this group's own [resetFrequency] to
  /// match the currently-selected reporting [period] — e.g. a $100/week
  /// limit shows as $400 while viewing "Monthly". For [FinancePeriod.
  /// custom] (no fixed cadence), scales from a daily rate using
  /// [rangeDays] instead.
  ///
  /// If the group was created partway through the viewed [period] (a
  /// weekly budget viewed under "Monthly", a monthly budget viewed
  /// under "Yearly", etc.), a flat multiplier overstates it — the
  /// group didn't have that many of its own budget cycles yet. This
  /// scales down to only the cycles active since [periodStart]'s
  /// [createdAt], never below 0 and never above the flat amount. A
  /// group that already existed for the whole period (the common
  /// case) is unaffected.
  double scaledLimitAmount({
    required FinancePeriod period,
    required int rangeDays,
    required DateTime periodStart,
  }) {
    if (period == FinancePeriod.custom) {
      final dailyRate =
          limitAmount * resetFrequency.multiplierTo(BudgetResetFrequency.daily);
      return dailyRate * rangeDays;
    }
    final target = period == FinancePeriod.weekly
        ? BudgetResetFrequency.weekly
        : period == FinancePeriod.monthly
        ? BudgetResetFrequency.monthly
        : BudgetResetFrequency.yearly;
    final fullAmount = limitAmount * resetFrequency.multiplierTo(target);

    if (!createdAt.isAfter(periodStart)) return fullAmount;
    final periodEnd = _periodEnd(period, periodStart);
    if (createdAt.isAfter(periodEnd)) return 0;

    // Calendar-month granularity for the yearly view: a year cleanly
    // divides into named months (Jan..Dec), so count those directly
    // rather than approximating with ~30-day chunks — that
    // approximation drifts enough across a full year (28-31 day
    // months) to matter, unlike the shorter periods below.
    if (period == FinancePeriod.yearly &&
        resetFrequency == BudgetResetFrequency.monthly) {
      // Creation month counts as active (e.g. created in June → June
      // through December = 7 of 12 months).
      final monthsActive = 13 - createdAt.month;
      return fullAmount * monthsActive / 12;
    }

    // Everything else: coarse whole-cycle counting, sized from
    // creation forward — e.g. a weekly budget's first "week" runs
    // creation day..+6, not aligned to any calendar week. Quantized to
    // whole cycles (not exact-date precision), then clamped so a
    // period that's slightly longer than an exact multiple of the
    // cycle (e.g. a 30/31-day month vs. 4 even 7-day weeks) never
    // reports more than the flat amount.
    final cycleDays = switch (resetFrequency) {
      BudgetResetFrequency.daily => 1,
      BudgetResetFrequency.weekly => 7,
      BudgetResetFrequency.monthly => 30,
      BudgetResetFrequency.yearly => 365,
    };
    final activeDays = periodEnd.difference(createdAt).inDays + 1;
    final cyclesActive = (activeDays / cycleDays).ceil();
    final cyclesPerPeriod = resetFrequency.multiplierTo(target);
    return fullAmount * (cyclesActive / cyclesPerPeriod).clamp(0, 1);
  }

  // Mirrors FinanceController's own _periodEnd — the period's actual
  // last day, unlike FinancePeriod.range()'s offset-0 "now" cap.
  DateTime _periodEnd(FinancePeriod period, DateTime periodStart) {
    switch (period) {
      case FinancePeriod.weekly:
        return periodStart.add(const Duration(days: 6));
      case FinancePeriod.monthly:
        return DateTime(periodStart.year, periodStart.month + 1, 0);
      case FinancePeriod.yearly:
        return DateTime(periodStart.year, 12, 31);
      case FinancePeriod.custom:
        return periodStart;
    }
  }
}
