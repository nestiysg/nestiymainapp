import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../theme/app_theme.dart';
import '../../items/models/item_model.dart';
import '../../../shared/widgets/item_photo.dart';
import '../../../shared/services/family_service.dart';
import '../../items/widgets/usage_sheet.dart';

// Which numeric field the card shows (and adjusts via the +/- buttons).
enum GroupItemCardField { quantity, limit }

class GroupItemCard extends StatelessWidget {
  const GroupItemCard({
    super.key,
    required this.item,
    required this.displayField,
    required this.onValueTap,
    required this.onDetailsTap,
    this.onIncrement,
    this.onDecrement,
    this.onReset,
    this.onFillToLimit,
    this.onUsageTap,
    this.hideLowStockBadge = false,
    this.hideCategoryChip = false,
  });

  final ItemModel item;
  final GroupItemCardField displayField;
  final VoidCallback onValueTap;
  final VoidCallback onDetailsTap;
  // Limit-display mode: classic +/- stepper.
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  // Quantity-display mode: quick actions to zero out or fill to the limit.
  final VoidCallback? onReset;
  final VoidCallback? onFillToLimit;
  // How long the item lasts: opens the sheet to see or change it.
  final VoidCallback? onUsageTap;
  final bool hideLowStockBadge;
  final bool hideCategoryChip;

  bool get _hasLowStock => item.isLowStock;
  bool get _isQuantity => displayField == GroupItemCardField.quantity;
  int get _value => _isQuantity ? item.currentStock : item.lowStockLimit;
  // Quantity highlights low-stock state; limit always uses the neutral style.
  bool get _highlightLowStock => _isQuantity && _hasLowStock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _hasLowStock
            ? AppTheme.errorColor.withValues(alpha: 0.04)
            : AppTheme.white,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Thumbnail ─────────────────────────────────────
          _Thumbnail(item: item),
          const SizedBox(width: 10),

          // ── Item Details (Name + Code + Low Stock Badge) ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Item name (bold)
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!hideCategoryChip &&
                    (item.category ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      item.category!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.greyColor,
                      ),
                    ),
                  ),
                ],
                if (_hasLowStock && !hideLowStockBadge) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'LOW STOCK',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.errorColor,
                      ),
                    ),
                  ),
                ],
                if (onUsageTap != null) _UsageLine(item: item, onTap: onUsageTap!),
              ],
            ),
          ),

          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  // ── Quantity: [⊘ reset] [value] [✓ fill] ──
                  // ── Limit: [-] [value] [+] ────────────────
                  _isQuantity
                      ? _QuickActionButton(
                          icon: Icons.block,
                          color: AppTheme.errorColor,
                          onTap: _value > 0 ? onReset : null,
                        )
                      : _StepperButton(
                          icon: Icons.remove,
                          onTap: _value > 0 ? onDecrement : null,
                        ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: onValueTap,
                    child: Container(
                      width: 56,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _highlightLowStock
                            ? AppTheme.errorColor.withValues(alpha: 0.08)
                            : AppTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _highlightLowStock
                              ? AppTheme.errorColor.withValues(alpha: 0.3)
                              : AppTheme.dividerColor,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$_value',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _highlightLowStock
                                ? AppTheme.errorColor
                                : AppTheme.textColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _isQuantity
                      ? _QuickActionButton(
                          icon: Icons.check,
                          color: AppTheme.successColor,
                          onTap: _value < item.lowStockLimit
                              ? onFillToLimit
                              : null,
                        )
                      : _StepperButton(icon: Icons.add, onTap: onIncrement),
                ],
              ),
              const SizedBox(height: 8),

              // ── Details Button (not for family members) ─────────
              if (Get.find<FamilyService>().canEdit)
                GestureDetector(
                onTap: onDetailsTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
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
      borderRadius: BorderRadius.circular(4),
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

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: onTap == null ? 0.04 : 0.10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: onTap == null ? 0.2 : 0.45), width: 1.2),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: disabled
              ? AppTheme.backgroundColor
              : AppTheme.primaryColor.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: disabled
                ? AppTheme.dividerColor
                : AppTheme.primaryColor.withValues(alpha: 0.45),
            width: 1.2,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: disabled ? AppTheme.greyTint1 : AppTheme.primaryColor,
        ),
      ),
    );
  }
}

/// "Lasts about 7 days · runs out 3 Dec" (or "Running out soon"); while Eggi is
/// still learning, a quiet prompt for those who can set it.
class _UsageLine extends StatelessWidget {
  const _UsageLine({required this.item, required this.onTap});
  final ItemModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = usageLabel(item);
    if (label == null && !Get.find<FamilyService>().canEdit) return const SizedBox.shrink();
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
            Icon(warn ? Icons.schedule_rounded : Icons.hourglass_bottom_rounded, size: 14, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label ?? 'How long does it last?',
                style: TextStyle(fontSize: 12, fontWeight: warn ? FontWeight.w700 : FontWeight.w500, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
