// The glass background always paints the page colour, even over nothing (a transparent page
// behind it showed black on the phone, Dec 2026).

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nestiy_mobile_app/shared/widgets/glass_background.dart';
import 'package:nestiy_mobile_app/theme/app_theme.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('page colour everywhere (${dark ? 'dark' : 'light'})', (tester) async {
      AppTheme.isDark = dark;
      addTearDown(() => AppTheme.isDark = false);
      final key = GlobalKey();
      await tester.pumpWidget(
        // black underneath, as on the phone when nothing else paints
        Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(
            color: Colors.black,
            child: RepaintBoundary(key: key, child: const GlassBackground(child: SizedBox.expand())),
          ),
        ),
      );
      final image = await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await boundary.toImage();
        return (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      });
      // the bottom-left corner is far from both glows: it must be the page colour, not black
      final size = tester.getSize(find.byType(GlassBackground));
      final w = size.width.toInt(), h = size.height.toInt();
      final i = ((h - 2) * w + 2) * 4;
      final page = AppTheme.backgroundColor;
      expect(image!.getUint8(i), closeTo((page.r * 255).round(), 6));
      expect(image.getUint8(i + 1), closeTo((page.g * 255).round(), 6));
      expect(image.getUint8(i + 2), closeTo((page.b * 255).round(), 6));
    });
  }
}
