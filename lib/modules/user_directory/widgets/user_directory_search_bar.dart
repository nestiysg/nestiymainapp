import 'package:flutter/material.dart';

import '../../../shared/widgets/custom_textfield.dart';
import '../../../theme/app_theme.dart';
import '../user_directory_controller.dart';

class UserDirectorySearchBar extends StatelessWidget {
  const UserDirectorySearchBar({super.key, required this.controller});

  final UserDirectoryController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: CustomTextField(
        hint: 'Search users by email...',
        prefixIcon: Icon(Icons.search, color: AppTheme.greyTint1),
        fillColor: Colors.white,
        onChanged: controller.search,
        initialValue: controller.searchQuery.value,
      ),
    );
  }
}
