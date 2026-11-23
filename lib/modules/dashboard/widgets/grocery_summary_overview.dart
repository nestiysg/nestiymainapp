import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import 'grocery_summary_donut_chart.dart';
import 'grocery_summary_totals_column.dart';

/// The 3D ring (in stock vs needed) with the totals under it.
class GrocerySummaryOverview extends GetView<DashboardController> {
  const GrocerySummaryOverview({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = controller.totalItemsCount.value;
      final lowStock = controller.lowStockCount.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GrocerySummaryDonutChart(totalItems: total, lowStockItems: lowStock),
          const SizedBox(height: 6),
          GrocerySummaryTotalsColumn(totalItems: total, outOfStock: lowStock, horizontal: true),
        ],
      );
    });
  }
}
