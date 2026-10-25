import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../api/grocery_api.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/services/data_change_service.dart';
import '../../items/models/item_model.dart';
import '../widgets/group_item_card.dart';
import '../../../shared/services/family_service.dart';

enum _SearchField { name, code }

class GroupItemsController extends GetxController {
  final _api = GroceryApi();

  // ── Pagination ──────────────────────────────────────────────
  static const int pageSize = 10;
  int _offset = 0;
  String _activeSearchTerm = '';
  _SearchField _activeSearchField = _SearchField.name;
  final hasMore = true.obs;
  final isLoadingMore = false.obs;

  // ── State ────────────────────────────────────────────────────
  final isLoading = false.obs;
  final items = <ItemModel>[].obs;
  final lowStockItems = <ItemModel>[].obs;
  final searchQuery = ''.obs;
  final lowStockCount = 0.obs;

  // ── Controllers ──────────────────────────────────────────────
  final searchController = TextEditingController();

  // ── Route parameters ─────────────────────────────────────────
  late String groupId;
  late String groupName;
  GroupItemCardField displayField = GroupItemCardField.quantity;

  @override
  void onInit() {
    super.onInit();
    groupId = Get.parameters['groupId'] ?? '';
    // Decode the group name in case it was URL encoded (e.g., spaces become %20)
    groupName = Uri.decodeComponent(Get.parameters['groupName'] ?? 'Group');

    final args = Get.arguments;
    if (args is Map && args['displayField'] is GroupItemCardField) {
      displayField = args['displayField'] as GroupItemCardField;
    }
    // Family members can change quantities, not low-stock limits.
    if (!Get.find<FamilyService>().canEdit) displayField = GroupItemCardField.quantity;

    if (groupId.isEmpty) {
      customSnackBar(text: 'This group could not be opened.', type: SnackBarType.error);
      Get.back();
      return;
    }

    fetchLowStockCount();
    fetchItems();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchItems({bool refresh = true}) async {
    if (groupId.isEmpty) return;

    try {
      if (refresh) {
        isLoading.value = true;
        _offset = 0;
        hasMore.value = true;
        items.clear();
      }

      final fetched = await _api.items(
        groupId: groupId,
        q: _activeSearchTerm,
        byCode: _activeSearchField == _SearchField.code,
        offset: _offset,
        limit: pageSize,
      );

      if (refresh) {
        items.assignAll(fetched);
      } else {
        items.addAll(fetched);
      }
      _offset += fetched.length;

      hasMore.value = fetched.length == pageSize;
      await fetchLowStockCount();
    } catch (e) {
      customSnackBar(text: 'Failed to load items', type: SnackBarType.error);
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchTap() {
    final raw = searchController.text.trim();
    final normalized = raw.toLowerCase();

    searchQuery.value = normalized;
    _activeSearchTerm = normalized;
    _activeSearchField = _detectSearchField(raw);

    fetchItems(refresh: true);
  }

  void onClearSearch() {
    searchController.clear();
    searchQuery.value = '';
    _activeSearchTerm = '';
    _activeSearchField = _SearchField.name;
    fetchItems(refresh: true);
  }

  _SearchField _detectSearchField(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return _SearchField.name;

    final looksLikeCode =
        trimmed.startsWith('#') ||
        trimmed.toUpperCase().startsWith('ITEM-') ||
        trimmed.contains('-');

    return looksLikeCode ? _SearchField.code : _SearchField.name;
  }

  Future<void> fetchLowStockCount() async {
    if (groupId.isEmpty) return;

    try {
      lowStockCount.value = (await _api.items(groupId: groupId, lowStockOnly: true)).length;
    } catch (_) {
      // keep the previous count
    }
  }

  Future<void> loadMore() async {
    if (!hasMore.value || isLoadingMore.value) return;

    isLoadingMore.value = true;
    try {
      await fetchItems(refresh: false);
    } finally {
      isLoadingMore.value = false;
    }
  }

  @override
  Future<void> refresh() async {
    await fetchItems(refresh: true);
  }

  Future<void> fetchLowStockItems() async {
    if (groupId.isEmpty) return;

    try {
      lowStockItems.assignAll(await _api.items(groupId: groupId, lowStockOnly: true));
    } catch (e) {
      customSnackBar(
        text: 'Failed to load low stock items.',
        type: SnackBarType.error,
      );
    }
  }

  Future<void> updateItemQuantity({
    required ItemModel item,
    required int newQty,
  }) async {
    await _updateItemAmounts(item: item, currentStock: newQty);
  }

  Future<void> updateItemLimit({
    required ItemModel item,
    required int newLimit,
  }) async {
    await _updateItemAmounts(item: item, lowStockLimit: newLimit);
  }

  Future<void> _updateItemAmounts({
    required ItemModel item,
    int? currentStock,
    int? lowStockLimit,
  }) async {
    final nextQty = currentStock ?? item.currentStock;
    final nextLimit = lowStockLimit ?? item.lowStockLimit;

    if (nextQty < 0 || nextLimit < 0) {
      customSnackBar(
        text: 'Amount cannot be negative',
        type: SnackBarType.error,
      );
      return;
    }


    try {
      // nestiy.com works out "low on stock" and may send a "Running low" notification.
      final saved = await _api.setStock(item.id, currentStock: nextQty, lowStockLimit: nextLimit);

      _syncLocalItem(
        itemId: item.id,
        currentStock: nextQty,
        lowStockLimit: nextLimit,
        isLowStock: saved.isLowStock,
        updatedAt: saved.updatedAt,
      );

      await fetchLowStockCount();

      // Notify listeners that data has changed
      Get.find<DataChangeService>().notifyDataChanged();
    } catch (_) {
      customSnackBar(
        text: 'Failed to update item. Please try again.',
        type: SnackBarType.error,
      );
    }
  }

  void _syncLocalItem({
    required String itemId,
    required int currentStock,
    required int lowStockLimit,
    required bool isLowStock,
    required DateTime updatedAt,
  }) {
    final updatedVisibleItems = items
        .map(
          (item) => item.id == itemId
              ? _copyItem(
                  item,
                  currentStock: currentStock,
                  lowStockLimit: lowStockLimit,
                  isLowStock: isLowStock,
                  updatedAt: updatedAt,
                )
              : item,
        )
        .toList();

    final updatedLowStockItems = lowStockItems
        .map(
          (item) => item.id == itemId
              ? _copyItem(
                  item,
                  currentStock: currentStock,
                  lowStockLimit: lowStockLimit,
                  isLowStock: isLowStock,
                  updatedAt: updatedAt,
                )
              : item,
        )
        .where((item) => item.isLowStock)
        .toList();

    items.assignAll(updatedVisibleItems);
    lowStockItems.assignAll(updatedLowStockItems);
  }

  ItemModel _copyItem(
    ItemModel source, {
    int? currentStock,
    int? lowStockLimit,
    bool? isLowStock,
    DateTime? updatedAt,
  }) {
    return ItemModel(
      id: source.id,
      itemCode: source.itemCode,
      name: source.name,
      category: source.category,
      nameLowercase: source.nameLowercase,
      groupId: source.groupId,
      groupCode: source.groupCode,
      currentStock: currentStock ?? source.currentStock,
      lowStockLimit: lowStockLimit ?? source.lowStockLimit,
      isLowStock: isLowStock ?? source.isLowStock,
      unit: source.unit,
      qrCode: source.qrCode,
      imageUrl: source.imageUrl,
      thumbUrl: source.thumbUrl,
      largeUrl: source.largeUrl,
      photoId: source.photoId,
      isActive: source.isActive,
      createdAt: source.createdAt,
      updatedAt: updatedAt ?? source.updatedAt,
    );
  }

  void onItemCardTap(ItemModel item) {
    Get.toNamed(Routes.ADD_ITEM, arguments: item)?.then((result) {
      if (result == true) {
        fetchItems();
      }
    });
  }

  void onReviewLowStockTap() {
    fetchLowStockItems();
    Get.toNamed(Routes.groupLowStock(groupId, groupName));
  }

  void onAddItemTap() {
    Get.toNamed(
      Routes.ADD_ITEM,
      arguments: {'groupId': groupId, 'groupName': groupName},
    )?.then((result) {
      if (result == true) {
        fetchItems(refresh: true);
      }
    });
  }

  Future<void> deleteItem(ItemModel item) async {
    try {
      await _api.deleteItem(item.id);
      items.removeWhere((i) => i.id == item.id);
      customSnackBar(
        text: 'Item deleted successfully.',
        type: SnackBarType.success,
      );
      await fetchLowStockCount();
    } catch (e) {
      customSnackBar(text: 'Failed to delete item.', type: SnackBarType.error);
    }
  }
}
