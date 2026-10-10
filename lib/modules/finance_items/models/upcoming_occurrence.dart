import '../../finance/models/finance_group_model.dart';

/// A single not-yet-occurred recurring transaction, projected forward
/// from a [FinanceRecurringRuleModel]'s `nextRunDate`. Not persisted —
/// computed on demand by `FinanceController.upcomingOccurrencesForGroup`.
class UpcomingOccurrence {
  const UpcomingOccurrence({
    required this.date,
    required this.amount,
    required this.currency,
    required this.frequency,
    this.note,
  });

  final DateTime date;
  final double amount;
  final String currency;
  final BudgetResetFrequency frequency;
  final String? note;
}
