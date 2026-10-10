import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../finance/controllers/finance_controller.dart';
import 'finance_summary_donut_chart.dart';
import 'finance_summary_totals_column.dart';

/// Totals column + donut chart, side by side.
class FinanceSummaryOverview extends GetView<FinanceController> {
  const FinanceSummaryOverview({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: FinanceSummaryTotalsColumn(
              currency: controller.summaryCurrency,
              income: controller.projectedTotalIncome,
              expense: controller.projectedTotalExpense,
              cashflow: controller.projectedCashflow,
            ),
          ),
          const SizedBox(width: 14),
          FinanceSummaryDonutChart(
            income: controller.projectedTotalIncome,
            expense: controller.projectedTotalExpense,
            savedPercent: controller.projectedSavedPercent,
          ),
        ],
      ),
    );
  }
}
