import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import 'stock_trend_chart.dart';
import 'grocery_summary_totals_column.dart';

/// The last 30 days of how much of the list was stocked, with the totals under it.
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
          // an older website keeps no history: then only the totals show
          if (controller.stockHistory.isNotEmpty) ...[StockTrendChart(days: controller.stockHistory.toList()), const SizedBox(height: 14)],
          GrocerySummaryTotalsColumn(totalItems: total, outOfStock: lowStock, horizontal: true),
        ],
      );
    });
  }
}
