import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Total Items / Out of Stock text column.
class GrocerySummaryTotalsColumn extends StatelessWidget {
  const GrocerySummaryTotalsColumn({super.key, required this.totalItems, required this.outOfStock, this.horizontal = false});

  final int totalItems;
  final int outOfStock;

  /// Side by side (under the ring) instead of one above the other.
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final total = _StatBlock(dotColor: AppTheme.primaryColor, label: 'Total Items', value: '$totalItems');
    final out = _StatBlock(dotColor: AppTheme.accentColor, label: 'Needed', value: '$outOfStock');
    if (horizontal) {
      return Row(
        children: [
          Expanded(child: total),
          Expanded(child: out),
        ],
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [total, const SizedBox(height: 14), out]);
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.dotColor, required this.label, required this.value});

  final Color dotColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label.toUpperCase(),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.4, color: AppTheme.greyColor),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textColor),
        ),
      ],
    );
  }
}
