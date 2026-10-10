import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Empty state for the Finance Items List page — shown when the
/// group has no transactions yet, or none match the active search.
class FinanceItemsEmptyState extends StatelessWidget {
  const FinanceItemsEmptyState({super.key, required this.isSearchFiltered});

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
                  : Icons.receipt_long_outlined,
              size: 56,
              color: AppTheme.greyTint1,
            ),
            const SizedBox(height: 16),
            Text(
              isSearchFiltered
                  ? 'No items match your search'
                  : 'No items yet',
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
                'Tap + to log your first transaction for this group',
                style: TextStyle(fontSize: 13, color: AppTheme.greyTint1),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}
