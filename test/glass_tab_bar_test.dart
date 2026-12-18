// The floating glass tab bar (owner, Dec 2026, like WhatsApp's): tap or drag to a tab.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nestiy_mobile_app/shared/widgets/glass_segmented.dart';
import 'package:nestiy_mobile_app/shared/widgets/glass_tab_bar.dart';

const _tabs = [
  GlassTab(label: 'Dashboard', assetPath: 'assets/images/home.svg'),
  GlassTab(label: 'Groups', assetPath: 'assets/images/groups.svg'),
  GlassTab(label: 'Scan', assetPath: 'assets/images/qr.svg'),
  GlassTab(label: 'Settings', assetPath: 'assets/images/settings.svg'),
];

void main() {
  Future<List<int>> pump(WidgetTester tester) async {
    final picked = <int>[];
    var selected = 0;
    await tester.pumpWidget(MaterialApp(
      home: StatefulBuilder(
        builder: (context, setState) => Scaffold(
          extendBody: true,
          body: const SizedBox.expand(),
          bottomNavigationBar: GlassTabBar(
            tabs: _tabs,
            selected: selected,
            onSelect: (i) => setState(() {
              picked.add(i);
              selected = i;
            }),
          ),
        ),
      ),
    ));
    return picked;
  }

  testWidgets('tapping a tab picks it and the highlight slides there', (tester) async {
    final picked = await pump(tester);
    final before = tester.getCenter(find.byKey(const Key('glass-tab-highlight')));
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(picked, [3]);
    final after = tester.getCenter(find.byKey(const Key('glass-tab-highlight')));
    expect(after.dx, greaterThan(before.dx));
    expect((after.dx - tester.getCenter(find.text('Settings')).dx).abs(), lessThan(2));
  });

  testWidgets('dragging along the bar moves the highlight and picks where it stops', (tester) async {
    final picked = await pump(tester);
    final gesture = await tester.startGesture(tester.getCenter(find.text('Dashboard')));
    await gesture.moveBy(const Offset(40, 0));
    await gesture.moveTo(tester.getCenter(find.text('Settings')));
    await tester.pump();
    expect((tester.getCenter(find.byKey(const Key('glass-tab-highlight'))).dx - tester.getCenter(find.text('Settings')).dx).abs(), lessThan(30));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(picked, [3]);
  });

  testWidgets('the period bar: tap or drag, and the green highlight slides there', (tester) async {
    final picked = <int>[];
    var selected = 1;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: StatefulBuilder(
              builder: (context, setState) => GlassSegmented(
                labels: const ['Weekly', 'Monthly', 'Yearly', 'All'],
                selected: selected,
                onSelect: (i) => setState(() {
                  picked.add(i);
                  selected = i;
                }),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Yearly'));
    await tester.pumpAndSettle();
    expect(picked, [2]);
    expect((tester.getCenter(find.byKey(const Key('glass-segment-highlight'))).dx - tester.getCenter(find.text('Yearly')).dx).abs(), lessThan(2));

    final gesture = await tester.startGesture(tester.getCenter(find.text('Yearly')));
    await gesture.moveBy(const Offset(-30, 0));
    await gesture.moveTo(tester.getCenter(find.text('Weekly')));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(picked, [2, 0]);
  });
}
