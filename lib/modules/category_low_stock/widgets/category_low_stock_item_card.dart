import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../items/models/item_model.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../theme/app_theme.dart';
import '../controllers/category_low_stock_controller.dart';
import 'find_in_stores_sheet.dart';
import '../../../shared/widgets/item_photo.dart';

class CategoryLowStockItemCard extends StatelessWidget {
  final ItemModel item;

  const CategoryLowStockItemCard({super.key, required this.item});

  // A running-out item with enough left today still needs a restock's worth.
  int get needed => item.isLowStock
      ? (item.lowStockLimit - item.currentStock).clamp(0, 999)
      : CategoryLowStockController.shoppedQuantity(item) - item.currentStock;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _Thumbnail(item: item),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (item.groupName ?? item.groupCode).toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.greyColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Stock: ${item.currentStock} / ${item.lowStockLimit} Limit',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.greyColor,
                        ),
                      ),
                      if (item.isRunningOut && !item.isLowStock) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.schedule_rounded, size: 14, color: AppTheme.warningAccent),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Running out soon',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.warningAccent),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    border: Border.all(
                      color: AppTheme.primaryColor.withValues(alpha: 0.18),
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'NEEDED',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text.rich(
                        TextSpan(
                          text: '$needed',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryColor,
                          ),
                          children: [
                            TextSpan(
                              text: ' ${item.unit.capitalizeFirst}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _AskNestiyButton(
                    onTap: () => FindInStoresSheet.show(context, item.name),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    label: 'Shopped',
                    variant: ButtonVariant.secondary,
                    height: 46,
                    prefixIcon: Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: AppTheme.primaryColor,
                    ),
                    onPressed: () => Get.find<CategoryLowStockController>()
                        .markAsShopped(context: context, item: item),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Ask Nestiy": opens [FindInStoresSheet]. My Wallet's secondary button style.
class _AskNestiyButton extends StatelessWidget {
  const _AskNestiyButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      label: 'Ask Nestiy',
      variant: ButtonVariant.secondary,
      height: 46,
      prefixIcon: const Icon(Icons.auto_awesome_rounded, size: 18),
      onPressed: onTap,
    );
  }
}
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.item});

  final ItemModel item;

  static const double _size = 48;

  // The small copy loads fast and stays on the phone; tap to see the photo full screen.
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: _size,
        height: _size,
        padding: const EdgeInsets.all(4),
        color: AppTheme.backgroundColor,
        child: ItemPhoto(
          url: item.listImageUrl,
          viewUrl: item.viewImageUrl,
          title: item.name,
          placeholderIcon: Icons.inventory_2_outlined,
        ),
      ),
    );
  }
}
