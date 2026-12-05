import 'dart:io';

import 'package:get/get.dart';

import '../modules/groups/models/group_model.dart';
import '../modules/items/models/item_model.dart';
import 'api_client.dart';

/// Totals for the Dashboard's grocery card.
class GrocerySummary {
  const GrocerySummary({required this.totalGroups, required this.totalItems, required this.lowStockCount, required this.lowStock});
  final int totalGroups;
  final int totalItems;
  final int lowStockCount;
  final List<ItemModel> lowStock;
}

/// Smart Grocery on nestiy.com (api/grocery.php).
class GroceryApi {
  ApiClient get _api => Get.find<ApiClient>();

  static List<ItemModel> _items(Map<String, dynamic> r) =>
      ((r['items'] as List?) ?? const []).map((e) => ItemModel.fromJson((e as Map).cast<String, dynamic>())).toList();

  /// Groups with their item and low-stock counts. [q] = name starts with;
  /// [byName] sorts A–Z (else newest first).
  Future<List<GroupModel>> groups({String q = '', bool byName = false, int offset = 0, int limit = 100}) async {
    final r = await _api.get(
      'grocery',
      'groups',
      query: {if (q.isNotEmpty) 'q': q, if (byName) 'order': 'name', 'offset': '$offset', 'limit': '$limit'},
    );
    return ((r['groups'] as List?) ?? const []).map((e) => GroupModel.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<GroupModel> saveGroup({String? id, String? groupCode, required String name}) async {
    final r = await _api.post('grocery', 'group_save', {
      if (id != null) 'id': id,
      if (groupCode != null) 'groupCode': groupCode,
      'name': name,
    });
    return GroupModel.fromJson((r['group'] as Map).cast<String, dynamic>());
  }

  /// Removes the group with its items and their photos.
  Future<void> deleteGroup(String id) => _api.post('grocery', 'group_delete', {'id': id});

  /// Items sorted by name. Without [groupId]: across all groups. [byCode] searches item codes.
  Future<List<ItemModel>> items({
    String? groupId,
    String q = '',
    bool byCode = false,
    bool lowStockOnly = false,
    int offset = 0,
    int limit = 100,
  }) async {
    final r = await _api.get(
      'grocery',
      'items',
      query: {
        if (groupId != null) 'groupId': groupId,
        if (q.isNotEmpty) 'q': q,
        if (q.isNotEmpty && byCode) 'field': 'code',
        if (lowStockOnly) 'lowStock': '1',
        'offset': '$offset',
        'limit': '$limit',
      },
    );
    return _items(r);
  }

  /// One item by its ID, or by a scanned item code / QR code. Null when not found.
  Future<ItemModel?> item({String? id, String? code}) async {
    try {
      final r = await _api.get('grocery', 'item', query: {if (id != null) 'id': id, if (code != null) 'code': code});
      return ItemModel.fromJson((r['item'] as Map).cast<String, dynamic>());
    } on ApiException catch (e) {
      if (e.isNotFound) return null;
      rethrow;
    }
  }

  /// Creates or updates an item. [photoId]: leave out to keep the photo, '' to remove it.
  Future<ItemModel> saveItem({
    String? id,
    required String groupId,
    required String name,
    required String unit,
    required int lowStockLimit,
    int? currentStock,
    String? itemCode,
    String? qrCode,
    String? photoId,
  }) async {
    final r = await _api.post('grocery', 'item_save', {
      if (id != null) 'id': id,
      'groupId': groupId,
      'name': name,
      'unit': unit,
      'lowStockLimit': lowStockLimit,
      if (currentStock != null) 'currentStock': currentStock,
      if (itemCode != null) 'itemCode': itemCode,
      if (qrCode != null) 'qrCode': qrCode,
      if (photoId != null) 'photoId': photoId.isEmpty ? null : photoId,
    });
    return ItemModel.fromJson((r['item'] as Map).cast<String, dynamic>());
  }

  /// Changes the stock and/or the low-stock limit (the server works out "low").
  Future<ItemModel> setStock(String id, {int? currentStock, int? lowStockLimit}) async {
    final r = await _api.post('grocery', 'item_stock', {
      'id': id,
      if (currentStock != null) 'currentStock': currentStock,
      if (lowStockLimit != null) 'lowStockLimit': lowStockLimit,
    });
    return ItemModel.fromJson((r['item'] as Map).cast<String, dynamic>());
  }

  Future<void> deleteItem(String id) => _api.post('grocery', 'item_delete', {'id': id});

  Future<GrocerySummary> summary() async {
    final r = await _api.get('grocery', 'summary');
    return GrocerySummary(
      totalGroups: (r['totalGroups'] as num?)?.toInt() ?? 0,
      totalItems: (r['totalItems'] as num?)?.toInt() ?? 0,
      lowStockCount: (r['lowStockCount'] as num?)?.toInt() ?? 0,
      lowStock: ((r['lowStock'] as List?) ?? const []).map((e) => ItemModel.fromJson((e as Map).cast<String, dynamic>())).toList(),
    );
  }

  /// The share of the list that was stocked on each of the last [days] days (oldest first, today
  /// last; website v113). An older website answers with an error: callers show no graph.
  Future<List<StockDay>> stockHistory({int days = 30}) async {
    final r = await _api.get('grocery', 'stock_history', query: {'days': '$days'});
    return [for (final d in (r['days'] as List? ?? const [])) StockDay.fromJson((d as Map).cast<String, dynamic>())];
  }

  /// Marks an item available or not. The app shows no quantities: available is the count at its
  /// limit (at least 1), not available is 0. [canEdit]: an item with no limit gets limit 1, which
  /// only the owner and admins may set.
  Future<ItemModel> setAvailable(ItemModel item, bool available, {bool canEdit = true}) {
    final fixLimit = item.lowStockLimit < 1 && canEdit;
    final limit = item.lowStockLimit < 1 ? 1 : item.lowStockLimit;
    return setStock(item.id, currentStock: available ? limit : 0, lowStockLimit: fixLimit ? 1 : null);
  }

  /// Sets how many days the item usually lasts; null goes back to working it out from its restocks.
  Future<ItemModel> setUsageDays(String id, int? days) async {
    final r = await _api.post('grocery', 'item_usage', {'id': id, 'usageDays': days});
    return ItemModel.fromJson((r['item'] as Map).cast<String, dynamic>());
  }

  /// Gemini reads a receipt photo and matches its lines to the family's items. Changes nothing.
  Future<ReceiptScan> scanReceipt(File photo) async =>
      ReceiptScan.fromJson(await _api.upload('grocery', 'receipt_scan', field: 'photo', file: photo));

  /// Adds the confirmed quantities to the stock (a restock for each item).
  Future<List<ItemModel>> applyReceipt(Map<String, int> quantities) async {
    final r = await _api.post('grocery', 'receipt_apply', {
      'items': [
        for (final e in quantities.entries) {'id': e.key, 'quantity': e.value},
      ],
    });
    return _items(r);
  }

  /// Live shop listings for an item in the account's country ({items, sources}).
  /// Throws ApiException with code `needs_country` when the account has no country.
  Future<Map<String, dynamic>> findInStores(String itemName) =>
      _api.get('grocery', 'find_in_stores', query: {'itemName': itemName}, timeout: const Duration(seconds: 120));
}

/// One of the family's items found on a receipt.
class ReceiptMatch {
  const ReceiptMatch({
    required this.itemId,
    required this.name,
    required this.unit,
    required this.groupName,
    required this.currentStock,
    required this.lowStockLimit,
    required this.quantity,
    required this.lines,
  });

  final String itemId;
  final String name;
  final String unit;
  final String groupName;
  final int currentStock;
  final int lowStockLimit;

  /// How many were bought, as read from the receipt (the person can change it).
  final int quantity;

  /// The receipt lines that matched, as printed.
  final List<String> lines;

  factory ReceiptMatch.fromJson(Map<String, dynamic> j) => ReceiptMatch(
    itemId: j['itemId'] as String,
    name: (j['name'] as String?) ?? '',
    unit: (j['unit'] as String?) ?? 'pcs',
    groupName: (j['groupName'] as String?) ?? '',
    currentStock: (j['currentStock'] as num?)?.toInt() ?? 0,
    lowStockLimit: (j['lowStockLimit'] as num?)?.toInt() ?? 0,
    quantity: ((j['quantity'] as num?)?.toInt() ?? 1).clamp(1, 9999),
    lines: [for (final l in (j['lines'] as List? ?? const [])) '$l'],
  );
}

/// A receipt line that matches none of the family's items: it can be added as a new item.
class ReceiptNewItem {
  const ReceiptNewItem(this.text, this.name);

  /// The line as printed, e.g. "MEIJI FRSH MLK 2L".
  final String text;

  /// A name for the new item: Gemini's everyday name (website v114), else the line tidied up.
  final String name;

  /// "MEIJI FRSH MLK 2L  5.95" → "Meiji Frsh Mlk 2L": no price, words capitalised.
  /// "2 APPLE 1.00" → "Apple": no count in front ("2", "2x", "2 x", "x2"), no price after.
  static String tidy(String line) {
    var t = line.replaceAll(RegExp(r'\s+[\$€£]?\d+[.,]\d{2}\s*[A-Z]?$'), '').trim();
    t = stripCount(t);
    t = t.replaceAll(RegExp(r'\s+'), ' ');
    return t
        .split(' ')
        .map((w) => w.isEmpty || RegExp(r'\d').hasMatch(w) ? w : w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }
}

/// Takes a bought count off the front or back of a name ("2 Apple", "3x Banana", "Pear x2").
String stripCount(String name) {
  final t = name
      .trim()
      .replaceFirst(RegExp(r'^\d{1,3}\s*[xX×@]?\s+(?=\D)'), '')
      .replaceFirst(RegExp(r'^\d{1,3}[xX×]\s*(?=\D)'), '')
      .replaceFirst(RegExp(r'\s+[xX×]\s*\d{1,3}$'), '')
      .trim();
  return t.isEmpty ? name.trim() : t;
}

/// What a receipt scan found: the family's items on it, and the lines that match none.
class ReceiptScan {
  const ReceiptScan({this.store = '', this.matches = const [], this.unmatched = const [], this.newItems = const []});
  final String store;
  final List<ReceiptMatch> matches;
  final List<String> unmatched;

  /// The unmatched lines, each with a name to add it under.
  final List<ReceiptNewItem> newItems;

  factory ReceiptScan.fromJson(Map<String, dynamic> j) {
    final unmatched = [for (final l in (j['unmatched'] as List? ?? const [])) '$l'];
    final named = j['unmatchedItems'] is List
        ? [
            for (final u in (j['unmatchedItems'] as List).whereType<Map>())
              ReceiptNewItem(
                '${u['text'] ?? ''}',
                ('${u['name'] ?? ''}').trim().isNotEmpty ? stripCount('${u['name']}') : ReceiptNewItem.tidy('${u['text'] ?? ''}'),
              ),
          ]
        : [for (final l in unmatched) ReceiptNewItem(l, ReceiptNewItem.tidy(l))];
    return ReceiptScan(
      store: (j['store'] as String?) ?? '',
      matches: [for (final m in (j['matches'] as List? ?? const [])) ReceiptMatch.fromJson((m as Map).cast<String, dynamic>())],
      unmatched: unmatched,
      newItems: [
        for (final n in named)
          if (n.name.length >= 2) n,
      ],
    );
  }
}

/// One day of the stock graph: how many items were stocked (not low) of how many.
/// [percent] is null for days before anything was recorded.
class StockDay {
  const StockDay(this.date, this.percent, {this.total, this.inStock, this.restocked});
  final DateTime date;
  final double? percent;
  final int? total;
  final int? inStock;

  /// How many items were stocked (bought, marked available, from a receipt) that day; null from a
  /// website older than v147.
  final int? restocked;

  factory StockDay.fromJson(Map<String, dynamic> j) => StockDay(
    DateTime.parse(j['date'] as String),
    (j['percent'] as num?)?.toDouble(),
    total: (j['total'] as num?)?.toInt(),
    inStock: (j['inStock'] as num?)?.toInt(),
    restocked: (j['restocked'] as num?)?.toInt(),
  );
}
