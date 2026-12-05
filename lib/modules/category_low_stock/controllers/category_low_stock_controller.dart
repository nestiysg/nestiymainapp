import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../../../api/photo_api.dart';
import '../../items/models/item_model.dart';
import '../../groups/models/group_model.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../api/grocery_api.dart';
import '../../../theme/app_theme.dart';
import 'dart:ui' as ui;

class CategoryLowStockController extends GetxController with LiveRefresh {
  final _api = GroceryApi();
  final isLoadingGroups = false.obs;
  final isLoadingItems = false.obs;
  final groups = <GroupModel>[].obs;
  final isExporting = false.obs;
  final selectedGroup = Rxn<GroupModel>();
  final groupLowStockItems = <ItemModel>[].obs;

  /// "All": every group's items that ran out or are running out (the default, owner Dec 2026).
  static final allGroup = GroupModel(
    id: allGroupId,
    groupCode: '',
    name: 'All',
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
  );
  static const allGroupId = '__all__';

  /// The picker's choices: All first, then the groups.
  List<GroupModel> get choices => [allGroup, ...groups];

  @override
  void onInit() {
    super.onInit();
    fetchGroups();
    listenForChanges();
  }

  /// After a change anywhere (or the app coming back): the groups and this group's list, no spinner.
  @override
  Future<void> reloadQuietly() async {
    try {
      groups.assignAll(await _api.groups());
      final selected = selectedGroup.value;
      if (selected == null) return;
      final now = choices.firstWhereOrNull((g) => g.id == selected.id);
      if (now == null) {
        await onGroupChanged(allGroup);
      } else {
        selectedGroup.value = now;
        await fetchLowStockItemsForGroup(now.id, quiet: true);
      }
    } catch (_) {}
  }

  Future<void> fetchGroups() async {
    isLoadingGroups.value = true;
    try {
      final groupList = await _api.groups();
      groups.assignAll(groupList);

      // All is the default: everything to buy, from every group.
      if (selectedGroup.value == null) await onGroupChanged(allGroup);
    } finally {
      isLoadingGroups.value = false;
    }
  }

  Future<void> onGroupChanged(GroupModel? group) async {
    selectedGroup.value = group;
    groupLowStockItems.clear();
    if (group == null) return;
    await fetchLowStockItemsForGroup(group.id);
  }

  Future<void> fetchLowStockItemsForGroup(String groupId, {bool quiet = false}) async {
    if (!quiet) isLoadingItems.value = true;
    try {
      final selected = selectedGroup.value;
      final all = groupId == allGroupId;
      final fetched = await _api.items(groupId: all ? null : groupId, lowStockOnly: true, limit: all ? 500 : 100);
      if (selectedGroup.value?.id != groupId) return; // another group was picked meanwhile
      final items = fetched.map((item) {
        final resolvedGroupName = (item.groupName ?? '').trim().isNotEmpty ? item.groupName : selected?.name;

        return item.copyWith(groupName: resolvedGroupName);
      }).toList();
      groupLowStockItems.assignAll(items);
    } finally {
      isLoadingItems.value = false;
    }
  }

  void onItemCardTap(ItemModel item) {
    // TODO: Implement navigation to item details if needed
  }

  Future<void> markAsShopped({required BuildContext context, required ItemModel item}) async {
    if (!item.isNeeded) return;

    final confirmed = await _showMarkShoppedDialog(context: context, item: item);
    if (!confirmed) return;

    final nextQty = shoppedQuantity(item);

    try {
      await _api.setStock(item.id, currentStock: nextQty);

      groupLowStockItems.removeWhere((i) => i.id == item.id);

      Get.find<DataChangeService>().notifyDataChanged();
      customSnackBar(text: '${item.name} marked as shopped.');
    } catch (_) {
      customSnackBar(text: 'Failed to update item. Please try again.', type: SnackBarType.error);
    }
  }

  Future<bool> _showMarkShoppedDialog({required BuildContext context, required ItemModel item}) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          backgroundColor: Colors.transparent,
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Header (title + close button) ─────────────
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 26),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Mark as Shopped?',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.of(ctx).pop(false),
                        child: const Icon(Icons.close, color: Colors.white, size: 24),
                      ),
                    ],
                  ),
                ),
                // ── Message ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 14, height: 1.5, color: AppTheme.greyColor),
                      children: [
                        const TextSpan(text: 'This marks '),
                        TextSpan(
                          text: '"${item.name}"',
                          style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textColor),
                        ),
                        const TextSpan(text: ' as available and takes it off the shopping list.'),
                      ],
                    ),
                  ),
                ),
                // ── Action button ─────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: CustomButton(
                    label: 'Mark Shopped',
                    prefixIcon: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                    width: double.infinity,
                    onPressed: () => Navigator.of(ctx).pop(true),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    return result ?? false;
  }

  Future<void> exportShoppingListAsImage({required BuildContext context, required GlobalKey previewKey, required String groupName}) async {
    // Network images load asynchronously — make sure they're decoded into
    // the cache before we screenshot, otherwise the PNG captures placeholders.
    await Future.wait(
      groupLowStockItems.map((i) => i.listImageUrl).whereType<String>().where((url) => url.isNotEmpty).map((url) async {
        try {
          await precacheImage(NetworkImage(url, headers: PhotoApi.headers), context);
        } catch (_) {
          // Best effort: a failed precache just falls back to the placeholder.
        }
      }),
    );

    // One full frame so the cached images are drawn into the RepaintBoundary.
    await Future.delayed(const Duration(milliseconds: 100));
    await WidgetsBinding.instance.endOfFrame;
    try {
      RenderRepaintBoundary boundary = previewKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final pngBytes = byteData.buffer.asUint8List();
      final xFile = XFile.fromData(pngBytes, mimeType: 'image/png', name: 'shopping_list.png');
      await SharePlus.instance.share(
        ShareParams(files: [xFile], subject: 'Shopping List for $groupName', sharePositionOrigin: Rect.fromLTWH(0, 0, 100, 100)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to share shopping list: $e')));
    }
  }

  /// The (hidden) count after shopping: available again, or, for an item that is only running
  /// out (still available), one more limit's worth, so it counts as a restock.
  static int shoppedQuantity(ItemModel item) =>
      item.currentStock < item.lowStockLimit ? item.lowStockLimit : item.currentStock + (item.lowStockLimit < 1 ? 1 : item.lowStockLimit);
}
