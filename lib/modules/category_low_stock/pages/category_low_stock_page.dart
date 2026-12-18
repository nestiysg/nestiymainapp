import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nestiy_mobile_app/modules/category_low_stock/widgets/category_low_stock_item_card.dart';
import 'package:nestiy_mobile_app/shared/widgets/custom_button.dart';
import '../../../api/photo_api.dart';
import '../../group_items/widgets/group_items_empty_state.dart';
import '../../../theme/app_theme.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../controllers/category_low_stock_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/glass_background.dart';

class CategoryLowStockPage extends GetView<CategoryLowStockController> {
  static final GlobalKey _shareKey = GlobalKey();
  const CategoryLowStockPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(
        leadingIcon: Icons.arrow_back,
        title: 'Shopping List',
        leadingOnTap: () => Get.back(),
        // Back from the shops: scan the receipt to restock what was bought.
        actionIcon: Icons.receipt_long_rounded,
        actionOnTap: () => Get.toNamed(Routes.RECEIPT_SCAN)?.then((changed) {
          if (changed == true) controller.fetchGroups();
        }),
      ),
      body: GlassBackground(child: Column(
        children: [
          // Group search modal trigger
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Obx(
              // by id, so the list can reload underneath without losing the choice
              () => DropdownButtonFormField<String>(
                key: ValueKey(controller.selectedGroup.value?.id),
                initialValue:
                    controller.choices.any(
                      (g) => g.id == controller.selectedGroup.value?.id,
                    )
                    ? controller.selectedGroup.value?.id
                    : null,
                items: controller.choices
                    .map(
                      (group) => DropdownMenuItem(
                        value: group.id,
                        child: Text(group.name),
                      ),
                    )
                    .toList(),
                onChanged: (id) => controller.onGroupChanged(
                  controller.choices.firstWhereOrNull((g) => g.id == id),
                ),
                decoration: const InputDecoration(
                  labelText: 'Select Group',
                  border: OutlineInputBorder(),
                ),
                isExpanded: true,
              ),
            ),
          ),
          // Export widget (hidden, only in tree when exporting)
          Obx(() {
            if (!controller.isExporting.value) return const SizedBox.shrink();
            final items = controller.groupLowStockItems;
            if (items.isEmpty) return const SizedBox.shrink();
            return RepaintBoundary(
              key: _shareKey,
              child: Container(
                color: AppTheme.white,
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: items.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                            'Appliance',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }
                    final item = items[index - 1];
                    return ListTile(
                      title: Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: Text(
                        item.isAvailable ? 'Running out' : 'To buy',
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          }),
          // Export Shopping List button
          Obx(() {
            final items = controller.groupLowStockItems;
            final group = controller.selectedGroup.value;
            if (group == null || items.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: CustomButton(
                label: 'Export Shopping List',
                prefixIcon: const Icon(Icons.share),
                height: 48,
                onPressed: () async {
                  showDialog(
                    context: context,
                    barrierDismissible: true,
                    builder: (context) {
                      final GlobalKey previewKey = GlobalKey();
                      return Dialog(
                        insetPadding: const EdgeInsets.all(16),
                        backgroundColor: Colors.transparent,
                        child: Card(
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Header
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 18,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.shopping_bag,
                                        color: Colors.white,
                                        size: 26,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Shopping List',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.5,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => Get.back(),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Export preview
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8,
                                    bottom: 14,
                                  ),
                                  child: ExportShoppingListPreview(
                                    groupName:
                                        group.id ==
                                            CategoryLowStockController
                                                .allGroupId
                                        ? 'Shopping list'
                                        : group.name,
                                    items: items,
                                    repaintKey: previewKey,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    0,
                                    20,
                                    18,
                                  ),
                                  child: CustomButton(
                                    prefixIcon: const Icon(Icons.share),
                                    label: 'Share',
                                    onPressed: () async {
                                      await controller
                                          .exportShoppingListAsImage(
                                            context: context,
                                            previewKey: previewKey,
                                            groupName:
                                                group.id ==
                                                    CategoryLowStockController
                                                        .allGroupId
                                                ? 'Shopping list'
                                                : group.name,
                                          );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          }),
          // ...existing UI widgets (dropdown, button, list, etc.)
          // Visible UI (original card-based list)
          Expanded(
            child: Obx(() {
              if (controller.selectedGroup.value == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'Please select a group to view low stock items.',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.greyColor,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              final items = controller.groupLowStockItems;
              if (controller.isLoadingItems.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (items.isEmpty) {
                return const GroupItemsEmptyState(
                  isSearchFiltered: false,
                  allStocked: true,
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return CategoryLowStockItemCard(item: item);
                },
              );
            }),
          ),
        ],
      )),
    );
  }
}

class ExportShoppingListPreview extends StatelessWidget {
  final String groupName;
  final List items;
  final Key? repaintKey;
  const ExportShoppingListPreview({
    required this.groupName,
    required this.items,
    this.repaintKey,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: repaintKey,
      child: Container(
        color: AppTheme.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10, top: 10),
              child: Text(
                groupName,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
            ...items.asMap().entries.map((entry) {
              final item = entry.value;
              final imageUrl = item.listImageUrl as String?;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        _ExportThumbnail(imageUrl: imageUrl),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          item.isAvailable ? 'Running out' : 'To buy',
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (entry.key != items.length - 1)
                    Divider(
                      height: 18,
                      thickness: 1,
                      color: AppTheme.greyTint2,
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ExportThumbnail extends StatelessWidget {
  const _ExportThumbnail({required this.imageUrl});

  final String? imageUrl;

  static const double _size = 40;

  @override
  Widget build(BuildContext context) {
    final hasImage = (imageUrl ?? '').isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: _size,
        height: _size,
        color: AppTheme.backgroundColor,
        child: hasImage
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                headers: PhotoApi.headers,
                errorBuilder: (_, __, ___) => _placeholder(),
              )
            : _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return Center(
      child: Icon(
        Icons.inventory_2_outlined,
        size: 18,
        color: AppTheme.greyTint1,
      ),
    );
  }
}
