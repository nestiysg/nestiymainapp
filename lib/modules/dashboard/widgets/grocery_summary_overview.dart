import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import 'stock_trend_chart.dart';

/// The last 30 days: how much of the list was stocked, and how many items were stocked each day.
/// (The total / needed numbers under it were removed, owner Dec 2026.)
class GrocerySummaryOverview extends GetView<DashboardController> {
  const GrocerySummaryOverview({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // an older website keeps no history: then there's no graph
      if (controller.stockHistory.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: StockTrendChart(days: controller.stockHistory.toList()),
      );
    });
  }
}
