import 'package:flutter/material.dart';

import '../../../shared/widgets/nestiy.dart';

/// Empty state for the Finance Items List page — shown when the
/// group has no transactions yet, or none match the active search.
class FinanceItemsEmptyState extends StatelessWidget {
  const FinanceItemsEmptyState({super.key, required this.isSearchFiltered});

  final bool isSearchFiltered;

  @override
  Widget build(BuildContext context) {
    return isSearchFiltered
        ? const NestiyMessage(
            pose: NestiyPose.thinking,
            title: 'No transactions match your search',
            message: 'Try another word, or search by the transaction code (FTX-…).',
          )
        : const NestiyMessage(
            pose: NestiyPose.sleeping,
            title: 'No transactions yet',
            message: 'Tap + to add your first one. I’ll keep the totals for you.',
          );
  }
}
