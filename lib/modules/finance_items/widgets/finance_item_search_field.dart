import 'package:flutter/material.dart';

import '../../../shared/widgets/custom_textfield.dart';
import '../../../theme/app_theme.dart';

/// Search box for filtering a finance group's items by ID or note text.
class FinanceItemSearchField extends StatelessWidget {
  const FinanceItemSearchField({
    super.key,
    required this.controller,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: CustomTextField(
        controller: controller,
        hint: 'Search items by ID or Name',
        prefixIcon: Icon(Icons.search_rounded, color: AppTheme.greyTint1),
        onFieldSubmitted: onSubmitted,
        onChanged: onSubmitted,
        filled: true,
        fillColor: AppTheme.backgroundColor,
        borderColor: AppTheme.dividerColor,
        borderRadius: BorderRadius.circular(12),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }
}
