import 'package:flutter/material.dart';

import '../../../../shared/widgets/nestiy.dart';

class GroupItemsEmptyState extends StatelessWidget {
  const GroupItemsEmptyState({super.key, required this.isSearchFiltered, this.allStocked = false});

  final bool isSearchFiltered;

  /// For low-stock lists: nothing is running low.
  final bool allStocked;

  @override
  Widget build(BuildContext context) {
    if (allStocked) {
      return const NestiyMessage(
        pose: NestiyPose.celebrate,
        title: 'Everything is stocked!',
        message: 'Nothing is running low. I’ll let you know when something drops to its limit.',
      );
    }
    return isSearchFiltered
        ? const NestiyMessage(
            pose: NestiyPose.thinking,
            title: 'No items match your search',
            message: 'Try the start of the item name, or scan its QR code.',
          )
        : const NestiyMessage(
            pose: NestiyPose.sleeping,
            title: 'No items yet',
            message: 'Tap + to add an item. Mark it Not available when it runs out, and it goes on your shopping list.',
          );
  }
}
