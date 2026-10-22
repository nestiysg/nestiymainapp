
import '../../../app/config.dart';

import '../../finance/models/finance_group_model.dart';

class FinanceItemModel {
  final String id; // ID on nestiy.com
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
  final String? photoId;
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
    this.photoId,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// From the nestiy.com API (finance.php). [billUrl] is a full address;
  /// load it with the sign-in token (ApiClient.photoHeaders).
  factory FinanceItemModel.fromJson(Map<String, dynamic> j) => FinanceItemModel(
    id: j['id'] as String,
    itemCode: (j['itemCode'] as String?) ?? '',
    type: FinanceGroupType.fromName(j['type'] as String?),
    groupId: (j['groupId'] as String?) ?? '',
    groupCode: (j['groupCode'] as String?) ?? '',
    groupName: (j['groupName'] as String?) ?? '',
    currency: (j['currency'] as String?) ?? 'USD',
    amount: (j['amount'] as num?)?.toDouble() ?? 0,
    note: j['note'] as String?,
    noteLowercase: ((j['note'] as String?) ?? '').toLowerCase(),
    date: DateTime.fromMillisecondsSinceEpoch((j['date'] as num?)?.toInt() ?? 0),
    isRecurring: j['isRecurring'] == true,
    recurringFrequency: j['recurringFrequency'] == null ? null : BudgetResetFrequency.fromName(j['recurringFrequency'] as String?),
    recurringRuleId: j['recurringRuleId'] as String?,
    billUrl: j['billUrl'] == null ? null : AppConfig.absolute(j['billUrl'] as String),
    photoId: j['photoId'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch((j['createdAt'] as num?)?.toInt() ?? 0),
    updatedAt: DateTime.fromMillisecondsSinceEpoch((j['updatedAt'] as num?)?.toInt() ?? 0),
  );
}
