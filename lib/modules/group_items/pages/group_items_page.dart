import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_textfield.dart';
import '../../../theme/app_theme.dart';
import '../controllers/group_items_controller.dart';
import '../widgets/group_item_card.dart';
import '../widgets/group_items_empty_state.dart';
import '../../../shared/widgets/nestiy.dart';
import '../../../shared/services/family_service.dart';

class GroupItemsPage extends GetView<GroupItemsController> {
  const GroupItemsPage({super.key});

  Widget _buildLowStockAlert() {
    return Obx(() {
      final count = controller.lowStockCount.value;
      if (count == 0) return const SizedBox.shrink();

      final itemText = count == 1 ? 'item is' : 'items are';

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.warningCream,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.warningBorder),
          ),
          child: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: AppTheme.warningAccent,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'To buy',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.warningHeading,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$count $itemText not available or running out.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.warningAccent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: controller.onReviewLowStockTap,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.warningBorder),
                  ),
                  child: Text(
                    'Review',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.warningAccent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: CustomAppBar(
          leadingIcon: Icons.arrow_back,
          title: controller.groupName,
          leadingOnTap: () => Get.back(),
        ),
        // Family members can only change quantities.
        floatingActionButton: Obx(
          () => !Get.find<FamilyService>().canEdit
              ? const SizedBox.shrink()
              : AddFab(onPressed: controller.onAddItemTap, tooltip: 'Add item'),
        ),
        body: Column(
          children: [
            // ── Search Bar ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: CustomTextField(
                controller: controller.searchController,
                hint: 'Search items by name',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppTheme.greyTint1,
                ),
                onFieldSubmitted: (_) => controller.onSearchTap(),
                onChanged: (_) => controller.onSearchTap(),
                filled: true,
                fillColor: AppTheme.white,
                borderColor: AppTheme.dividerColor,
                borderRadius: BorderRadius.circular(8),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
            ),
            const NestiyTip(
              id: 'group_items',
              margin: EdgeInsets.fromLTRB(16, 0, 16, 12),
              message:
                  'Tap Available or Not available to switch it, or scan its QR code from the Scan tab. '
                  'Swipe left to delete. Items that aren’t available go on your shopping list.',
            ),
            _buildLowStockAlert(),

            // ── Column Headers ──────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: AppTheme.white,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'ITEM DETAILS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.greyColor,
                      ),
                    ),
                  ),
                  Text(
                    'STATUS',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.greyColor,
                    ),
                  ),
                ],
              ),
            ),

            // ── Items List ──────────────────────────────────────
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                final items = controller.items;

                if (items.isEmpty) {
                  return GroupItemsEmptyState(
                    isSearchFiltered: controller.searchQuery.value.isNotEmpty,
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.refresh,
                  color: AppTheme.primaryColor,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount:
                        items.length + (controller.hasMore.value ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Load more indicator at bottom
                      if (index == items.length) {
                        controller.loadMore();
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: Obx(
                              () => controller.isLoadingMore.value
                                  ? const CircularProgressIndicator()
                                  : const SizedBox.shrink(),
                            ),
                          ),
                        );
                      }

                      final item = items[index];
                      return Dismissible(
                        key: Key(item.id),
                        direction: Get.find<FamilyService>().canEdit
                            ? DismissDirection.endToStart
                            : DismissDirection.none,
                        confirmDismiss: (direction) async {
                          final result = await showDialog<bool>(
                            context: context,
                            barrierDismissible: true,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Item'),
                              content: Text(
                                'Are you sure you want to delete "${item.name}"? This cannot be undone.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red,
                                  ),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                          if (result == true) {
                            await controller.deleteItem(item);
                            return true;
                          }
                          return false;
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          decoration: BoxDecoration(color: Colors.red),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        child: Builder(
                          builder: (context) {
                            return GroupItemCard(
                              item: item,
                              hideCategoryChip: true,
                              onUsageTap: () => controller.onUsageTap(item),
                              onAvailableChanged: (v) =>
                                  controller.setAvailable(item, v),
                              onDetailsTap: () =>
                                  controller.onItemCardTap(item),
                            );
                          },
                        ),
                      );
                    },
                    separatorBuilder: (context, index) =>
                        Divider(height: 1, color: AppTheme.dividerColor),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
