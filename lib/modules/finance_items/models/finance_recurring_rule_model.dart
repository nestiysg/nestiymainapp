
import '../../finance/models/finance_group_model.dart';

class FinanceRecurringRuleModel {
  final String id; // ID on nestiy.com
  final String groupId;
  final String groupCode;
  final String groupName;
  final FinanceGroupType type;
  final String currency;
  final double amount;
  final String? note;
  final String noteLowercase;
  final BudgetResetFrequency frequency;
  final DateTime nextRunDate;
  final bool active;
  final DateTime? endDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FinanceRecurringRuleModel({
    required this.id,
    required this.groupId,
    required this.groupCode,
    required this.groupName,
    required this.type,
    required this.currency,
    required this.amount,
    this.note,
    this.noteLowercase = '',
    required this.frequency,
    required this.nextRunDate,
    this.active = true,
    this.endDate,
    required this.createdAt,
    required this.updatedAt,
  });

  /// From the nestiy.com API (finance.php).
  factory FinanceRecurringRuleModel.fromJson(Map<String, dynamic> j) => FinanceRecurringRuleModel(
    id: j['id'] as String,
    groupId: (j['groupId'] as String?) ?? '',
    groupCode: (j['groupCode'] as String?) ?? '',
    groupName: (j['groupName'] as String?) ?? '',
    type: FinanceGroupType.fromName(j['type'] as String?),
    currency: (j['currency'] as String?) ?? 'USD',
    amount: (j['amount'] as num?)?.toDouble() ?? 0,
    note: j['note'] as String?,
    noteLowercase: ((j['note'] as String?) ?? '').toLowerCase(),
    frequency: BudgetResetFrequency.fromName(j['frequency'] as String?),
    nextRunDate: DateTime.fromMillisecondsSinceEpoch((j['nextRunDate'] as num?)?.toInt() ?? 0),
    active: j['active'] != false,
    endDate: j['endDate'] == null ? null : DateTime.fromMillisecondsSinceEpoch((j['endDate'] as num).toInt()),
    createdAt: DateTime.fromMillisecondsSinceEpoch((j['createdAt'] as num?)?.toInt() ?? 0),
    updatedAt: DateTime.fromMillisecondsSinceEpoch((j['updatedAt'] as num?)?.toInt() ?? 0),
  );
}
