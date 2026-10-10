import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_theme.dart';
import '../controllers/add_finance_item_controller.dart';
import 'finance_read_only_id_field.dart';
import 'finance_section_header.dart';

/// Read-only, auto-generated Item ID section + helper text.
class FinanceItemIdField extends GetView<AddFinanceItemController> {
  const FinanceItemIdField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FinanceSectionHeader(
          icon: Icons.fingerprint_rounded,
          label: 'Item ID',
        ),
        FinanceReadOnlyIdField(value: controller.itemCode),
        const SizedBox(height: 8),
        Text(
          'System generated ID cannot be changed.',
          style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
        ),
      ],
    );
  }
}
