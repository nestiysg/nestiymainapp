import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Read-only, auto-generated ID box (used for the Item ID field).
class FinanceReadOnlyIdField extends StatelessWidget {
  const FinanceReadOnlyIdField({super.key, required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Row(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppTheme.greyColor,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          Icon(Icons.lock_outline_rounded, size: 20, color: AppTheme.greyTint1),
        ],
      ),
    );
  }
}
