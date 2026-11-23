// The Dashboard's 3D ring draws for every mix of in stock and needed, including none.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nestiy_mobile_app/modules/dashboard/widgets/grocery_summary_donut_chart.dart';

void main() {
  for (final (total, low) in [(19, 6), (10, 0), (5, 5), (0, 0), (3, 9), (1000, 1)]) {
    testWidgets('$low needed of $total', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 330,
              child: GrocerySummaryDonutChart(totalItems: total, lowStockItems: low),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final label = tester.getSemantics(find.byType(GrocerySummaryDonutChart)).label;
      if (total == 0) {
        expect(label, 'No items yet');
      } else {
        final inStock = ((total - low.clamp(0, total)) / total * 100).round();
        expect(label, '$inStock percent in stock, ${100 - inStock} percent needed');
      }
    });
  }
}
