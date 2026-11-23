// The Dashboard's 30-day graph draws for a full month, a part month and a first day, and touching
// it reads a day.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nestiy_mobile_app/api/grocery_api.dart';
import 'package:nestiy_mobile_app/modules/dashboard/widgets/stock_trend_chart.dart';

List<StockDay> _days(List<double?> pct) {
  final start = DateTime(2026, 10, 25);
  return [
    for (var i = 0; i < pct.length; i++)
      StockDay(
        start.add(Duration(days: i)),
        pct[i],
        total: pct[i] == null ? null : 20,
        inStock: pct[i] == null ? null : (pct[i]! / 5).round(),
      ),
  ];
}

Future<void> _show(WidgetTester tester, List<StockDay> days) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: SizedBox(width: 340, child: StockTrendChart(days: days)),
    ),
  ),
);

void main() {
  testWidgets('a full month: today, the change over 30 days, and the dates', (tester) async {
    await _show(tester, _days([for (var i = 0; i < 30; i++) 40.0 + i]));
    expect(tester.takeException(), isNull);
    expect(find.text('STOCKED TODAY'), findsOneWidget);
    expect(find.textContaining('69%'), findsOneWidget);
    expect(find.textContaining('14 of 20 items'), findsOneWidget);
    expect(find.text('+29% in 30 days'), findsOneWidget);
    expect(find.text('25 Oct'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('touching the graph reads that day', (tester) async {
    await _show(tester, _days([for (var i = 0; i < 30; i++) i < 15 ? 30 : 90]));
    final box = tester.getRect(find.byType(CustomPaint).last);
    await tester.tapAt(Offset(box.left + 30 + 2, box.center.dy)); // the first day
    await tester.pump();
    expect(find.text('STOCKED ON 25 OCT'), findsOneWidget);
    expect(find.textContaining('30%'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('STOCKED TODAY'), findsOneWidget);
  });

  testWidgets('recording started a week ago: no change chip until there is a start', (tester) async {
    await _show(tester, _days([for (var i = 0; i < 30; i++) i < 23 ? null : 50]));
    expect(tester.takeException(), isNull);
    expect(find.text('+0% since 17 Nov'), findsOneWidget);
    expect(find.textContaining('started keeping this graph'), findsNothing);
  });

  testWidgets('the first day: one point and a note', (tester) async {
    await _show(tester, _days([for (var i = 0; i < 30; i++) i < 29 ? null : 75]));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('started keeping this graph today'), findsOneWidget);
    expect(find.textContaining('in 30 days'), findsNothing);
  });
}
