import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/photo_api.dart';
import '../../../theme/app_theme.dart';
import '../../items/models/item_model.dart';
import '../controllers/dashboard_controller.dart';

/// Up to 4 out-of-stock items shown below the overview, inside the
/// Groceries card — same available-vs-limit row layout as the
/// Grocery tab's low-stock alert, just embedded in the summary card.
class GrocerySummaryOutOfStockList extends GetView<DashboardController> {
  const GrocerySummaryOutOfStockList({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.lowStockItems.take(4).toList();
      if (items.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            'OUT OF STOCK',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: AppTheme.greyColor,
            ),
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _OutOfStockItemRow(item: item),
            ),
          ),
        ],
      );
    });
  }
}

class _OutOfStockItemRow extends StatelessWidget {
  const _OutOfStockItemRow({required this.item});

  final ItemModel item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.accentColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _Thumbnail(imageUrl: item.imageUrl),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.groupName ?? item.groupCode,
                  style: TextStyle(fontSize: 11, color: AppTheme.greyColor),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${item.currentStock} ${item.unit.capitalizeFirst}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.accentColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Limit: ${item.lowStockLimit} ${item.unit.capitalizeFirst}',
                style: TextStyle(fontSize: 11, color: AppTheme.greyColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Item photo thumbnail, falling back to an inventory icon when no
/// image was set (or it fails to load).
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.imageUrl});

  final String? imageUrl;

  static const double _size = 40;

  @override
  Widget build(BuildContext context) {
    final hasImage = (imageUrl ?? '').isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: _size,
        height: _size,
        padding: const EdgeInsets.all(4),
        color: AppTheme.backgroundColor,
        child: hasImage
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                headers: PhotoApi.headers,
                loadingBuilder: (_, child, progress) {
                  if (progress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  );
                },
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
        color: AppTheme.greyTint1,
        size: 18,
      ),
    );
  }
}
