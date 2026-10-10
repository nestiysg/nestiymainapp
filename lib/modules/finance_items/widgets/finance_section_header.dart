import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Small icon + label header used above each field section on the
/// Add Finance Item page.
class FinanceSectionHeader extends StatelessWidget {
  const FinanceSectionHeader({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.primaryColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
