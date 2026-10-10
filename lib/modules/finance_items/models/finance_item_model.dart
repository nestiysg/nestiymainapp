
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../finance/models/finance_group_model.dart';

class FinanceItemModel {
  final String id; // Firestore document ID
  final String itemCode; // e.g. "FTX-XJWK-4821"
  final FinanceGroupType type;
  final String groupId;
  final String groupCode;
  final String groupName;
  final String currency;
  final double amount;
  final String? note;
  final String noteLowercase;
  final DateTime date;
  final bool isRecurring;
  final BudgetResetFrequency? recurringFrequency;
  final String? recurringRuleId;
  final String? billUrl;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FinanceItemModel({
    required this.id,
    required this.itemCode,
    required this.type,
    required this.groupId,
    required this.groupCode,
    required this.groupName,
    required this.currency,
    required this.amount,
    this.note,
    this.noteLowercase = '',
    required this.date,
    this.isRecurring = false,
    this.recurringFrequency,
    this.recurringRuleId,
    this.billUrl,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
    'itemCode': itemCode,
    'type': type.name,
    'groupId': groupId,
    'groupCode': groupCode,
    'groupName': groupName,
    'currency': currency,
    'amount': amount,
    'note': note,
    'noteLowercase': noteLowercase,
    'date': Timestamp.fromDate(date),
    'isRecurring': isRecurring,
    'recurringFrequency': recurringFrequency?.name,
    'recurringRuleId': recurringRuleId,
    'billUrl': billUrl,
    'isActive': isActive,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory FinanceItemModel.fromMap(String id, Map<String, dynamic> map) =>
      FinanceItemModel(
        id: id,
        itemCode: map['itemCode'] as String,
        type: FinanceGroupType.fromName(map['type'] as String?),
        groupId: map['groupId'] as String,
        groupCode: map['groupCode'] as String,
        groupName: map['groupName'] as String? ?? '',
        currency: map['currency'] as String? ?? 'USD',
        amount: (map['amount'] as num?)?.toDouble() ?? 0,
        note: map['note'] as String?,
        noteLowercase:
            map['noteLowercase'] as String? ??
            (map['note'] as String? ?? '').toLowerCase(),
        date: (map['date'] as Timestamp).toDate(),
        isRecurring: map['isRecurring'] as bool? ?? false,
        recurringFrequency: map['recurringFrequency'] == null
            ? null
            : BudgetResetFrequency.fromName(
                map['recurringFrequency'] as String?,
              ),
        recurringRuleId: map['recurringRuleId'] as String?,
        billUrl: map['billUrl'] as String?,
        isActive: map['isActive'] as bool? ?? true,
        createdAt: (map['createdAt'] as Timestamp).toDate(),
        updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      );
}
