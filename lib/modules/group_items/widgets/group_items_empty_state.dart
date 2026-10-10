import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';

class GroupItemsEmptyState extends StatelessWidget {
  const GroupItemsEmptyState({super.key, required this.isSearchFiltered});

  final bool isSearchFiltered;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSearchFiltered
                  ? Icons.search_off_rounded
                  : Icons.inventory_2_outlined,
              size: 56,
              color: AppTheme.greyTint1,
            ),
            const SizedBox(height: 16),
            Text(
              isSearchFiltered ? 'No items match your search' : 'No items yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.greyColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            if (!isSearchFiltered)
              Text(
                'Add items to this group to manage inventory',
                style: TextStyle(fontSize: 13, color: AppTheme.greyTint1),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}
