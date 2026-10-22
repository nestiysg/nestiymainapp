import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';

import '../modules/finance/models/finance_group_model.dart';
import '../modules/finance_items/models/finance_item_model.dart';
import '../modules/finance_items/models/finance_recurring_rule_model.dart';
import 'api_client.dart';

/// Totals for a period: what each group spent (or earned), what's still to come,
/// and the active recurring rules.
class FinanceSummary {
  const FinanceSummary({required this.spent, required this.upcoming, required this.rules});
  final Map<String, double> spent;
  final Map<String, double> upcoming;
  final List<FinanceRecurringRuleModel> rules;
}

/// One page of a group's transactions, with the total and count for the whole range.
class FinanceItemsPage {
  const FinanceItemsPage({required this.items, required this.total, required this.count});
  final List<FinanceItemModel> items;
  final double total;
  final int count;
}

/// Smart Wallet on nestiy.com (api/finance.php).
class FinanceApi {
  ApiClient get _api => Get.find<ApiClient>();

  static String? _tz;

  /// The phone's time zone (e.g. "Asia/Singapore"), so "monthly" repeats stay on the same day.
  static Future<String?> timeZone() async {
    if (_tz != null) return _tz;
    try {
      _tz = await FlutterTimezone.getLocalTimezone();
    } catch (_) {
      _tz = null;
    }
    return _tz;
  }

  static Map<String, double> _totals(dynamic m) =>
      m is Map ? m.map((k, v) => MapEntry(k.toString(), (v as num).toDouble())) : <String, double>{};

  static List<FinanceItemModel> _items(Map<String, dynamic> r) =>
      ((r['items'] as List?) ?? const []).map((e) => FinanceItemModel.fromJson((e as Map).cast<String, dynamic>())).toList();

  /// Groups in the user's order (reordered ones first), then by name.
  Future<List<FinanceGroupModel>> groups() async {
    final r = await _api.get('finance', 'groups');
    return ((r['groups'] as List?) ?? const []).map((e) => FinanceGroupModel.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<FinanceGroupModel> saveGroup({
    String? id,
    String? groupCode,
    required String name,
    required FinanceGroupType type,
    required String currency,
    required double limitAmount,
    required BudgetResetFrequency resetFrequency,
    String? iconId,
  }) async {
    final r = await _api.post('finance', 'group_save', {
      if (id != null) 'id': id,
      if (groupCode != null) 'groupCode': groupCode,
      'name': name,
      'type': type.name,
      'currency': currency,
      'limitAmount': limitAmount,
      'resetFrequency': resetFrequency.name,
      'iconId': iconId,
    });
    return FinanceGroupModel.fromJson((r['group'] as Map).cast<String, dynamic>());
  }

  /// Removes the group with its transactions, recurring rules and bill photos.
  Future<void> deleteGroup(String id) => _api.post('finance', 'group_delete', {'id': id});

  /// Saves the Finance tab's order (top first).
  Future<void> reorderGroups(List<String> ids) => _api.post('finance', 'groups_reorder', {'ids': ids});

  Future<FinanceSummary> summary({required DateTime start, required DateTime end, DateTime? upcomingUntil}) async {
    final r = await _api.get('finance', 'summary', query: {
      'start': '${start.millisecondsSinceEpoch}',
      'end': '${end.millisecondsSinceEpoch}',
      if (upcomingUntil != null) 'upcomingUntil': '${upcomingUntil.millisecondsSinceEpoch}',
    });
    return FinanceSummary(
      spent: _totals(r['spent']),
      upcoming: _totals(r['upcoming']),
      rules: ((r['rules'] as List?) ?? const []).map((e) => FinanceRecurringRuleModel.fromJson((e as Map).cast<String, dynamic>())).toList(),
    );
  }

  /// A group's transactions, newest first. [byCode] searches transaction codes, else notes.
  Future<FinanceItemsPage> items({
    required String groupId,
    DateTime? start,
    DateTime? end,
    String q = '',
    bool byCode = false,
    int offset = 0,
    int limit = 20,
  }) async {
    final r = await _api.get('finance', 'items', query: {
      'groupId': groupId,
      if (start != null) 'start': '${start.millisecondsSinceEpoch}',
      if (end != null) 'end': '${end.millisecondsSinceEpoch}',
      if (q.isNotEmpty) 'q': q,
      if (q.isNotEmpty && byCode) 'field': 'code',
      'offset': '$offset',
      'limit': '$limit',
    });
    return FinanceItemsPage(items: _items(r), total: (r['total'] as num?)?.toDouble() ?? 0, count: (r['count'] as num?)?.toInt() ?? 0);
  }

  /// A group's transactions dated after now, up to [until], soonest first.
  Future<List<FinanceItemModel>> upcoming({required String groupId, required DateTime until}) async {
    final r = await _api.get('finance', 'upcoming', query: {'groupId': groupId, 'until': '${until.millisecondsSinceEpoch}'});
    return _items(r);
  }

  Future<FinanceItemModel?> item(String id) async {
    try {
      final r = await _api.get('finance', 'item', query: {'id': id});
      return FinanceItemModel.fromJson((r['item'] as Map).cast<String, dynamic>());
    } on ApiException catch (e) {
      if (e.isNotFound) return null;
      rethrow;
    }
  }

  /// Creates or updates a transaction. A recurring one creates or updates its rule
  /// (or stops it when [isRecurring] turns off) on the server, which also fills in
  /// repeats owed since [date]. [photoId]: leave out to keep the bill, '' to remove it.
  Future<FinanceItemModel> saveItem({
    String? id,
    String? itemCode,
    required String groupId,
    required double amount,
    String? note,
    required DateTime date,
    required bool isRecurring,
    BudgetResetFrequency? recurringFrequency,
    String? photoId,
  }) async {
    final r = await _api.post('finance', 'item_save', {
      if (id != null) 'id': id,
      if (itemCode != null) 'itemCode': itemCode,
      'groupId': groupId,
      'amount': amount,
      'note': note,
      'date': date.millisecondsSinceEpoch,
      'isRecurring': isRecurring,
      if (isRecurring && recurringFrequency != null) 'recurringFrequency': recurringFrequency.name,
      'timeZone': ?(await timeZone()),
      if (photoId != null) 'photoId': photoId.isEmpty ? null : photoId,
    });
    return FinanceItemModel.fromJson((r['item'] as Map).cast<String, dynamic>());
  }

  /// [stopRecurring]: also stop its recurring rule ("this and all future").
  Future<void> deleteItem(String id, {bool stopRecurring = false}) =>
      _api.post('finance', 'item_delete', {'id': id, 'stopRecurring': stopRecurring});

  Future<List<FinanceRecurringRuleModel>> rules() async {
    final r = await _api.get('finance', 'rules');
    return ((r['rules'] as List?) ?? const []).map((e) => FinanceRecurringRuleModel.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  /// A new frequency starts counting from today; an amount or note change keeps the next date.
  Future<FinanceRecurringRuleModel> updateRule(String id, {required double amount, String? note, required BudgetResetFrequency frequency}) async {
    final r = await _api.post('finance', 'rule_update', {
      'id': id,
      'amount': amount,
      'note': note,
      'frequency': frequency.name,
      'timeZone': ?(await timeZone()),
    });
    return FinanceRecurringRuleModel.fromJson((r['rule'] as Map).cast<String, dynamic>());
  }

  /// Stops a rule; the transactions it already made stay.
  Future<void> stopRule(String id) => _api.post('finance', 'rule_stop', {'id': id});
}
