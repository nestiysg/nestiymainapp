import 'package:cloud_firestore/cloud_firestore.dart';

import '../../finance/models/finance_group_model.dart';

class FinanceRecurringRuleModel {
  final String id; // Firestore document ID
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

  Map<String, dynamic> toMap() => {
    'groupId': groupId,
    'groupCode': groupCode,
    'groupName': groupName,
    'type': type.name,
    'currency': currency,
    'amount': amount,
    'note': note,
    'noteLowercase': noteLowercase,
    'frequency': frequency.name,
    'nextRunDate': Timestamp.fromDate(nextRunDate),
    'active': active,
    'endDate': endDate == null ? null : Timestamp.fromDate(endDate!),
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory FinanceRecurringRuleModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) => FinanceRecurringRuleModel(
    id: id,
    groupId: map['groupId'] as String,
    groupCode: map['groupCode'] as String,
    groupName: map['groupName'] as String? ?? '',
    type: FinanceGroupType.fromName(map['type'] as String?),
    currency: map['currency'] as String? ?? 'USD',
    amount: (map['amount'] as num?)?.toDouble() ?? 0,
    note: map['note'] as String?,
    noteLowercase: map['noteLowercase'] as String? ?? '',
    frequency: BudgetResetFrequency.fromName(map['frequency'] as String?),
    nextRunDate: (map['nextRunDate'] as Timestamp).toDate(),
    active: map['active'] as bool? ?? true,
    endDate: (map['endDate'] as Timestamp?)?.toDate(),
    createdAt: (map['createdAt'] as Timestamp).toDate(),
    updatedAt: (map['updatedAt'] as Timestamp).toDate(),
  );
}
