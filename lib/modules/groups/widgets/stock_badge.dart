import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.lowStockCount});

  final int lowStockCount;

  bool get _hasLowStock => lowStockCount > 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: _hasLowStock
            ? AppTheme.errorColor.withValues(alpha: 0.1)
            : AppTheme.successColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _hasLowStock
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline,
            size: 13,
            color: _hasLowStock ? AppTheme.errorColor : AppTheme.successColor,
          ),
          const SizedBox(width: 4),
          Text(
            _hasLowStock ? '$lowStockCount Low Stock' : 'Good Stock',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _hasLowStock ? AppTheme.errorColor : AppTheme.successColor,
            ),
          ),
        ],
      ),
    );
  }
}
