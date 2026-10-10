import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

class GroupsEmptyState extends StatelessWidget {
  const GroupsEmptyState({super.key, required this.isFiltered});

  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isFiltered ? Icons.search_off : Icons.folder_open_outlined,
            size: 56,
            color: AppTheme.greyTint1,
          ),
          const SizedBox(height: 16),
          Text(
            isFiltered ? 'No groups match your search' : 'No groups yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.greyColor,
            ),
          ),
          const SizedBox(height: 6),
          if (!isFiltered)
            Text(
              'Tap the folder icon above to create your first group',
              style: TextStyle(fontSize: 13, color: AppTheme.greyTint1),
            ),
        ],
      ),
    );
  }
}
