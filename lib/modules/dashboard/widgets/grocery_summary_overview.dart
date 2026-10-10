import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import 'grocery_summary_donut_chart.dart';
import 'grocery_summary_totals_column.dart';

/// Totals column + donut chart, side by side.
class GrocerySummaryOverview extends GetView<DashboardController> {
  const GrocerySummaryOverview({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = controller.totalItemsCount.value;
      final lowStock = controller.lowStockCount.value;

      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: GrocerySummaryTotalsColumn(
              totalItems: total,
              outOfStock: lowStock,
            ),
          ),
          const SizedBox(width: 14),
          GrocerySummaryDonutChart(totalItems: total, lowStockItems: lowStock),
        ],
      );
    });
  }
}
