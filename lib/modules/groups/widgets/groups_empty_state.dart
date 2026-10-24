import 'package:flutter/material.dart';

import '../../../shared/widgets/nestiy.dart';

class GroupsEmptyState extends StatelessWidget {
  const GroupsEmptyState({super.key, required this.isFiltered});

  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    return isFiltered
        ? const NestiyMessage(
            pose: NestiyPose.thinking,
            title: 'No groups match your search',
            message: 'Try the start of the group name, or its code (NST-…).',
          )
        : const NestiyMessage(
            pose: NestiyPose.sleeping,
            title: 'No groups yet',
            message:
                'Make a group for each place you keep things, like Fridge, Pantry or Bathroom. '
                'Tap + at the top to create your first one.',
          );
  }
}
