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
    final r = await _api.get('grocery', 'groups', query: {
      if (q.isNotEmpty) 'q': q,
      if (byName) 'order': 'name',
      'offset': '$offset',
      'limit': '$limit',
    });
    return ((r['groups'] as List?) ?? const []).map((e) => GroupModel.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<GroupModel> saveGroup({String? id, String? groupCode, required String name}) async {
    final r = await _api.post('grocery', 'group_save', {if (id != null) 'id': id, if (groupCode != null) 'groupCode': groupCode, 'name': name});
    return GroupModel.fromJson((r['group'] as Map).cast<String, dynamic>());
  }

  /// Removes the group with its items and their photos.
  Future<void> deleteGroup(String id) => _api.post('grocery', 'group_delete', {'id': id});

  /// Items sorted by name. Without [groupId]: across all groups. [byCode] searches item codes.
  Future<List<ItemModel>> items({String? groupId, String q = '', bool byCode = false, bool lowStockOnly = false, int offset = 0, int limit = 100}) async {
    final r = await _api.get('grocery', 'items', query: {
      if (groupId != null) 'groupId': groupId,
      if (q.isNotEmpty) 'q': q,
      if (q.isNotEmpty && byCode) 'field': 'code',
      if (lowStockOnly) 'lowStock': '1',
      'offset': '$offset',
      'limit': '$limit',
    });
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

  /// Live shop listings for an item in the account's country ({items, sources}).
  /// Throws ApiException with code `needs_country` when the account has no country.
  Future<Map<String, dynamic>> findInStores(String itemName) =>
      _api.get('grocery', 'find_in_stores', query: {'itemName': itemName}, timeout: const Duration(seconds: 120));
}
