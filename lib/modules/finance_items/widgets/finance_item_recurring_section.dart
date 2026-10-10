import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_theme.dart';
import '../controllers/add_finance_item_controller.dart';
import 'finance_item_schedule_selector.dart';
import 'finance_recurring_toggle.dart';

/// Recurring card — switch, and (when on) a Schedule selector.
/// Saving creates/updates a background recurring rule that generates
/// future occurrences; its next-run date isn't shown or editable here.
class FinanceItemRecurringSection extends GetView<AddFinanceItemController> {
  const FinanceItemRecurringSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recurring',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Repeat this entry automatically.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.greyColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Obx(
                () => FinanceRecurringToggle(
                  value: controller.isRecurring.value,
                  onTap: controller.toggleRecurring,
                ),
              ),
            ],
          ),
          Obx(
            () => controller.isRecurring.value
                ? Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Schedule',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.greyColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const FinanceItemScheduleSelector(),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
