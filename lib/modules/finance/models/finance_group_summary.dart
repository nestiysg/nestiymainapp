import 'finance_group_model.dart';

/// A [FinanceGroupModel] paired with its computed spend for the
/// currently-selected period. Not persisted — recomputed on every
/// fetch by [FinanceController].
class FinanceGroupSummary {
  final FinanceGroupModel group;
  final double spent;
  // group.limitAmount rescaled to the currently-selected reporting
  // period (see FinanceGroupModel.scaledLimitAmount).
  final double scaledLimit;

  const FinanceGroupSummary({
    required this.group,
    required this.spent,
    required this.scaledLimit,
  });

  bool get hasLimit => scaledLimit > 0;

  bool get isOverLimit => hasLimit && spent > scaledLimit;

  double get diff => (spent - scaledLimit).abs();

  /// 0..1, clamped, for the progress bar. Neutral groups with no
  /// limit set are always shown as "full" but not flagged over.
  double get progress =>
      hasLimit ? (spent / scaledLimit).clamp(0, 1).toDouble() : 1.0;
}
