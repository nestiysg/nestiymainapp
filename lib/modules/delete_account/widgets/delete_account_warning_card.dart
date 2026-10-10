import 'package:flutter/material.dart';

import '../../../theme/theme.dart';

class DeleteAccountWarningCard extends StatelessWidget {
  const DeleteAccountWarningCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFB45309),
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Deleting your account will permanently remove your Nestiy access. This action cannot be undone.',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppTheme.greyColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
