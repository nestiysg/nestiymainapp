import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_theme.dart';
import '../../finance/models/finance_group_model.dart';
import '../controllers/add_finance_item_controller.dart';

/// Daily / Weekly / Monthly / Yearly segmented control for the
/// Recurring section's schedule.
class FinanceItemScheduleSelector extends GetView<AddFinanceItemController> {
  const FinanceItemScheduleSelector({super.key});

  static const _labels = {
    BudgetResetFrequency.daily: 'Daily',
    BudgetResetFrequency.weekly: 'Weekly',
    BudgetResetFrequency.monthly: 'Monthly',
    BudgetResetFrequency.yearly: 'Yearly',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Obx(
        () => Row(
          children: _labels.entries.map((entry) {
            final selected = entry.key == controller.recurringFrequency.value;
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(9),
                onTap: () => controller.selectSchedule(entry.key),
                child: Container(
                  height: 34,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.primaryColor.withValues(alpha: 0.14)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    entry.value,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? const Color(0xFF5A915F)
                          : AppTheme.greyColor,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
