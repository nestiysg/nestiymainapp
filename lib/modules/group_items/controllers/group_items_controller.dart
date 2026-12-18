import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../api/grocery_api.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/services/data_change_service.dart';
import '../../items/models/item_model.dart';
import '../../items/widgets/usage_sheet.dart';
import '../../../shared/services/family_service.dart';

enum _SearchField { name, code }

class GroupItemsController extends GetxController with LiveRefresh {
  final _api = GroceryApi();

  // ── Pagination ──────────────────────────────────────────────
  static const int pageSize = 10;
  int _offset = 0;
  String _activeSearchTerm = '';
  _SearchField _activeSearchField = _SearchField.name;
  final hasMore = true.obs;
  final isLoadingMore = false.obs;
  // Each fresh load gets a number; an older answer arriving late is dropped.
  int _load = 0;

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

  @override
  void onInit() {
    super.onInit();
    groupId = Get.parameters['groupId'] ?? '';
    // Decode the group name in case it was URL encoded (e.g., spaces become %20)
    groupName = Uri.decodeComponent(Get.parameters['groupName'] ?? 'Group');

    if (groupId.isEmpty) {
      customSnackBar(text: 'This group could not be opened.', type: SnackBarType.error);
      Get.back();
      return;
    }

    fetchItems();
    listenForChanges();
  }

  @override
  Future<void> reloadQuietly() async {
    await fetchItems(quiet: true);
    await fetchLowStockItems(quiet: true);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// refresh: load from the start (quiet: no spinner, keep the list until the new one arrives,
  /// and as many items as are shown now); otherwise add the next page.
  Future<void> fetchItems({bool refresh = true, bool quiet = false}) async {
    if (groupId.isEmpty) return;
    if (!refresh && isLoading.value) return;
    final load = refresh ? ++_load : _load;
    try {
      if (refresh && (!quiet || items.isEmpty)) isLoading.value = true;
      final offset = refresh ? 0 : _offset;
      final limit = refresh && quiet && items.length > pageSize ? items.length : pageSize;
      final fetched = await _api.items(
        groupId: groupId,
        q: _activeSearchTerm,
        byCode: _activeSearchField == _SearchField.code,
        offset: offset,
        limit: limit,
      );
      if (load != _load) return; // a newer load started meanwhile
      if (refresh) {
        items.assignAll(fetched);
      } else {
        final shown = {for (final i in items) i.id};
        items.addAll(fetched.where((i) => !shown.contains(i.id)));
      }
      _offset = offset + fetched.length;
      hasMore.value = fetched.length == limit;
      await fetchLowStockCount();
    } catch (e) {
      if (!quiet && load == _load) customSnackBar(text: 'Failed to load items', type: SnackBarType.error);
    } finally {
      if (load == _load) isLoading.value = false;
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

    final looksLikeCode = trimmed.startsWith('#') || trimmed.toUpperCase().startsWith('ITEM-') || trimmed.contains('-');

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

  Future<void> fetchLowStockItems({bool quiet = false}) async {
    if (groupId.isEmpty) return;

    try {
      lowStockItems.assignAll(await _api.items(groupId: groupId, lowStockOnly: true));
    } catch (e) {
      if (!quiet) customSnackBar(text: 'Failed to load low stock items.', type: SnackBarType.error);
    }
  }

  /// Available or not (the only stock state in the app). nestiy.com may then send "Running low".
  Future<void> setAvailable(ItemModel item, bool available) async {
    try {
      final saved = await _api.setAvailable(item, available, canEdit: Get.find<FamilyService>().canEdit);
      replaceItem(saved);
      await fetchLowStockCount();
      Get.find<DataChangeService>().notifyDataChanged();
    } catch (_) {
      customSnackBar(text: 'Failed to update item. Please try again.', type: SnackBarType.error);
    }
  }

  /// Puts the server's copy of an item in the lists (keeping the group name it was shown with).
  void replaceItem(ItemModel saved) {
    ItemModel keep(ItemModel old) => saved.copyWith(groupName: old.groupName, category: old.category);
    items.assignAll([for (final i in items) i.id == saved.id ? keep(i) : i]);
    lowStockItems.assignAll([
      for (final i in lowStockItems)
        if (i.id != saved.id) i else if (saved.isNeeded) keep(i),
    ]);
  }

  /// How long the item lasts: shows it, and lets the owner or an admin change it.
  Future<void> onUsageTap(ItemModel item) async {
    final saved = await showUsageSheet(item);
    if (saved != null) {
      replaceItem(saved);
      await fetchLowStockCount();
      Get.find<DataChangeService>().notifyDataChanged();
    }
  }

  void onItemCardTap(ItemModel item) {
    Get.toNamed(Routes.ADD_ITEM, arguments: item)?.then((result) {
      if (result == true) fetchItems(quiet: true);
    });
  }

  void onReviewLowStockTap() {
    fetchLowStockItems();
    Get.toNamed(Routes.groupLowStock(groupId, groupName));
  }

  void onAddItemTap() {
    Get.toNamed(Routes.ADD_ITEM, arguments: {'groupId': groupId, 'groupName': groupName})?.then((result) {
      if (result == true) fetchItems(quiet: true);
    });
  }

  Future<void> deleteItem(ItemModel item) async {
    try {
      await _api.deleteItem(item.id);
      items.removeWhere((i) => i.id == item.id);
      customSnackBar(text: 'Item deleted successfully.', type: SnackBarType.success);
      await fetchLowStockCount();
      Get.find<DataChangeService>().notifyDataChanged();
    } catch (e) {
      customSnackBar(text: 'Failed to delete item.', type: SnackBarType.error);
    }
  }
}
