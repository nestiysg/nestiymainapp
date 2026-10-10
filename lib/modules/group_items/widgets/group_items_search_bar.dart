import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';

class GroupItemsSearchBar extends StatelessWidget {
  const GroupItemsSearchBar({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        border: Border(bottom: BorderSide(color: AppTheme.dividerColor)),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: 'Search items by ID or Name',
          hintStyle: TextStyle(color: AppTheme.greyTint1, fontSize: 15),
          prefixIcon: Icon(Icons.search_rounded, color: AppTheme.greyTint1),
          suffixIcon: Icon(
            Icons.qr_code_2_rounded,
            color: AppTheme.greyColor,
            size: 22,
          ),
          filled: false,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }
}
