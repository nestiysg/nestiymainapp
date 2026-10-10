import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_theme.dart';
import '../controllers/create_finance_group_controller.dart';
import 'finance_group_currency_field.dart';
import 'finance_group_reset_selector.dart';
import 'finance_group_value_field.dart';

/// Budget / Target card — title, Value + Currency row, and the
/// Budget reset selector.
class FinanceGroupBudgetCard extends GetView<CreateFinanceGroupController> {
  const FinanceGroupBudgetCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => Text(
              controller.limitTitle,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: FinanceGroupValueField()),
              SizedBox(width: 10),
              Expanded(flex: 5, child: FinanceGroupCurrencyField()),
            ],
          ),
          const SizedBox(height: 12),
          const FinanceGroupResetSelector(),
        ],
      ),
    );
  }
}
