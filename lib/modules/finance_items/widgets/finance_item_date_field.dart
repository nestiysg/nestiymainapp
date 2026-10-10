import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../controllers/add_finance_item_controller.dart';
import 'finance_section_header.dart';

/// Tappable date box — opens a date picker, defaults to today.
class FinanceItemDateField extends GetView<AddFinanceItemController> {
  const FinanceItemDateField({super.key});

  static final _dateFormat = DateFormat('d MMM yyyy');

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FinanceSectionHeader(
          icon: Icons.calendar_today_outlined,
          label: 'Date',
        ),
        Obx(
          () => InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => controller.pickDate(context),
            child: Container(
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: Row(
                children: [
                  Text(
                    _dateFormat.format(controller.date.value),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Change',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
