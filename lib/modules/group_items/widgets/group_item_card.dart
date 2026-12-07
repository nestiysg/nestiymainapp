import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../theme/app_theme.dart';
import '../../items/models/item_model.dart';
import '../../../shared/widgets/availability_toggle.dart';
import '../../../shared/widgets/item_photo.dart';
import '../../../shared/services/family_service.dart';
import '../../items/widgets/usage_sheet.dart';

/// One item in a list: its photo, name, how long it lasts, and Available / Not available (the
/// only stock state in the app; tap to switch). Owners and admins also get Edit.
class GroupItemCard extends StatelessWidget {
  const GroupItemCard({
    super.key,
    required this.item,
    required this.onAvailableChanged,
    required this.onDetailsTap,
    this.onUsageTap,
    this.hideCategoryChip = false,
  });

  final ItemModel item;
  final ValueChanged<bool> onAvailableChanged;
  final VoidCallback onDetailsTap;
  // How long the item lasts: opens the sheet to see or change it.
  final VoidCallback? onUsageTap;
  final bool hideCategoryChip;

  @override
  Widget build(BuildContext context) {
    final out = !item.isAvailable;
    // Glass theme: each item is a glass card; one that isn't available gets a faint red wash.
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: AppTheme.glass(radius: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: out ? AppTheme.errorColor.withValues(alpha: 0.05) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Thumbnail(item: item),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!hideCategoryChip &&
                      (item.category ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.category!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.greyColor,
                      ),
                    ),
                  ],
                  if (onUsageTap != null)
                    _UsageLine(item: item, onTap: onUsageTap!),
                  if (lastStockedLabel(item) case final last?) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_available_rounded,
                          size: 14,
                          color: AppTheme.greyColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            last,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.greyColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AvailabilityToggle(
                  available: item.isAvailable,
                  compact: true,
                  onChanged: onAvailableChanged,
                ),
                if (Get.find<FamilyService>().canEdit)
                  GestureDetector(
                    onTap: onDetailsTap,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: AppTheme.greyTint1,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Edit',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.greyTint1,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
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

/// "Lasts about 7 days · runs out 3 Dec" (or "Running out soon"); while Nestiy is
/// still learning, a quiet prompt for those who can set it.
class _UsageLine extends StatelessWidget {
  const _UsageLine({required this.item, required this.onTap});
  final ItemModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = usageLabel(item);
    if (label == null && !Get.find<FamilyService>().canEdit) {
      return const SizedBox.shrink();
    }
    final warn = item.isRunningOut;
    final color = warn ? AppTheme.warningAccent : AppTheme.greyColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              warn ? Icons.schedule_rounded : Icons.hourglass_bottom_rounded,
              size: 14,
              color: color,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label ?? 'How long does it last?',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: warn ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
