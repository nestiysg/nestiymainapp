import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_theme.dart';
import '../controllers/create_finance_group_controller.dart';
import '../models/finance_group_model.dart';

/// Budget reset segmented control (Daily/Weekly/Monthly/Yearly) +
/// dynamic hint text below it.
class FinanceGroupResetSelector extends GetView<CreateFinanceGroupController> {
  const FinanceGroupResetSelector({super.key});

  static const _resetLabels = {
    BudgetResetFrequency.daily: 'Daily',
    BudgetResetFrequency.weekly: 'Weekly',
    BudgetResetFrequency.monthly: 'Monthly',
    BudgetResetFrequency.yearly: 'Yearly',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Budget reset',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppTheme.greyColor,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.dividerColor),
          ),
          child: Obx(
            () => Row(
              children: _resetLabels.entries.map((entry) {
                final selected = entry.key == controller.resetFrequency.value;
                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () => controller.selectReset(entry.key),
                    child: Container(
                      height: 36,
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
        ),
        const SizedBox(height: 8),
        Obx(
          () => Text(
            controller.resetHint,
            style: TextStyle(fontSize: 12, color: AppTheme.greyTint1),
          ),
        ),
      ],
    );
  }
}
