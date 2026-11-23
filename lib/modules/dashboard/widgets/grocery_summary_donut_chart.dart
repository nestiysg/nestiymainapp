import 'dart:math';

import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// In stock vs needed, as a glossy 3D ring seen from above at an angle (the owner's example,
/// Nov 2026): the "needed" section is pulled out of the ring, and each section has a label on a
/// leader line ("IN STOCK 68%"). Needed = low on stock or running out (the shopping list).
class GrocerySummaryDonutChart extends StatelessWidget {
  const GrocerySummaryDonutChart({super.key, required this.totalItems, required this.lowStockItems});

  final int totalItems;
  final int lowStockItems;

  static const double height = 210;

  @override
  Widget build(BuildContext context) {
    final low = lowStockItems.clamp(0, totalItems);
    final inStock = totalItems - low;
    final sections = <RingSection>[
      if (inStock > 0) RingSection('In stock', inStock / totalItems, AppTheme.primaryColor),
      if (low > 0) RingSection('Needed', low / totalItems, AppTheme.accentColor, pulledOut: true),
    ];
    final inStockPercent = totalItems > 0 ? (inStock / totalItems * 100).round() : 0;
    return Semantics(
      label: totalItems == 0 ? 'No items yet' : '$inStockPercent percent in stock, ${100 - inStockPercent} percent needed',
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: Ring3DPainter(
            sections: sections,
            emptyColor: AppTheme.greyTint2,
            labelColor: AppTheme.textColor,
            shadowColor: AppTheme.isDark ? Colors.black : const Color(0xFF1B3A2A),
          ),
        ),
      ),
    );
  }
}

/// One coloured section of the ring: a share of the whole (0–1).
class RingSection {
  const RingSection(this.label, this.fraction, this.color, {this.pulledOut = false});
  final String label;
  final double fraction;
  final Color color;

  /// Drawn a little out of the ring, to stand out.
  final bool pulledOut;
}

/// Draws [sections] as a tilted, extruded ring with gloss, a soft glow and a shadow, and a label
/// for each section. With no sections, an empty grey ring.
class Ring3DPainter extends CustomPainter {
  Ring3DPainter({required this.sections, required this.emptyColor, required this.labelColor, required this.shadowColor});

  final List<RingSection> sections;
  final Color emptyColor;
  final Color labelColor;
  final Color shadowColor;

  // How flat the ring looks (1 = seen from straight above), its thickness, the hole, and the gaps.
  static const double tilt = 0.52;
  static const double innerRatio = 0.56;
  static const double gap = 0.035;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = min(size.width * 0.27, (size.height - 40) / (2 * tilt + 0.25));
    final inner = outer * innerRatio;
    final depth = outer * 0.24;
    final center = Offset(size.width / 2, size.height / 2 - depth / 2);
    final pull = outer * 0.10;

    // Soft shadow on the ground under the ring.
    canvas.drawOval(
      Rect.fromCenter(center: center + Offset(0, depth + outer * tilt * 0.35), width: outer * 2.15, height: outer * tilt * 1.5),
      Paint()
        ..color = shadowColor.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    final parts = sections.isEmpty ? [RingSection('', 1, emptyColor)] : sections;
    // The pulled-out section faces the viewer, front right, like the example.
    final pulled = parts.indexWhere((s) => s.pulledOut);
    var start = -pi / 2;
    if (pulled >= 0) {
      final before = parts.take(pulled).fold<double>(0, (a, s) => a + s.fraction);
      start = pi / 4 - (before + parts[pulled].fraction / 2) * 2 * pi;
    }
    final slices = <_Slice>[];
    var a = start;
    for (final s in parts) {
      final sweep = s.fraction * 2 * pi;
      final g = parts.length > 1 ? min(gap, sweep * 0.25) : 0.0;
      final mid = a + sweep / 2;
      final off = s.pulledOut && parts.length > 1 ? Offset(cos(mid) * pull, sin(mid) * pull * tilt) : Offset.zero;
      slices.add(_Slice(s, a + g / 2, a + sweep - g / 2, center + off));
      a += sweep;
    }

    Offset p(Offset c, double angle, double r, [double dy = 0]) => Offset(c.dx + cos(angle) * r, c.dy + sin(angle) * r * tilt + dy);

    // Coloured glow behind each section, as in the example.
    for (final sl in slices) {
      canvas.drawPath(
        _topPath(sl, inner, outer, p),
        Paint()
          ..color = sl.section.color.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }

    // Back walls first (the inside of the ring seen through the hole), then the sections from
    // back to front: their ends, outer wall and top.
    for (final sl in slices) {
      _wall(canvas, sl, inner, depth, p, back: true);
    }
    final order = [...slices]..sort((x, y) => sin(x.mid).compareTo(sin(y.mid)));
    for (final sl in order) {
      if (parts.length > 1) {
        _end(canvas, sl, sl.a0, inner, outer, depth, p);
        _end(canvas, sl, sl.a1, inner, outer, depth, p);
      }
      _wall(canvas, sl, outer, depth, p, back: false);
      _top(canvas, sl, inner, outer, p);
    }

    if (sections.isNotEmpty) _labels(canvas, size, slices, center, outer, p);
  }

  Path _topPath(_Slice sl, double inner, double outer, Offset Function(Offset, double, double, [double]) p) {
    final path = Path()..moveTo(p(sl.c, sl.a0, outer).dx, p(sl.c, sl.a0, outer).dy);
    const steps = 48;
    for (var i = 1; i <= steps; i++) {
      final t = sl.a0 + (sl.a1 - sl.a0) * i / steps;
      final q = p(sl.c, t, outer);
      path.lineTo(q.dx, q.dy);
    }
    for (var i = steps; i >= 0; i--) {
      final t = sl.a0 + (sl.a1 - sl.a0) * i / steps;
      final q = p(sl.c, t, inner);
      path.lineTo(q.dx, q.dy);
    }
    return path..close();
  }

  void _top(Canvas canvas, _Slice sl, double inner, double outer, Offset Function(Offset, double, double, [double]) p) {
    final path = _topPath(sl, inner, outer, p);
    final bounds = path.getBounds();
    final c = sl.section.color;
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(c, Colors.white, 0.38)!, c, Color.lerp(c, Colors.black, 0.08)!],
          stops: const [0, 0.55, 1],
        ).createShader(bounds),
    );
    // Gloss: a thin bright line along the outer edge, strongest at the front.
    final edge = Path();
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final t = sl.a0 + (sl.a1 - sl.a0) * i / steps;
      final q = p(sl.c, t, outer - 1.5);
      i == 0 ? edge.moveTo(q.dx, q.dy) : edge.lineTo(q.dx, q.dy);
    }
    canvas.drawPath(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: 0.55),
    );
  }

  /// The outer wall (front half) or the inner wall seen through the hole (back half).
  void _wall(Canvas canvas, _Slice sl, double r, double depth, Offset Function(Offset, double, double, [double]) p, {required bool back}) {
    // Visible part of the slice: the front is sin(angle) > 0 (y down), the back is sin < 0.
    final ranges = _visible(sl.a0, sl.a1, back ? pi : 0);
    final c = sl.section.color;
    for (final (from, to) in ranges) {
      final path = Path();
      const steps = 40;
      for (var i = 0; i <= steps; i++) {
        final q = p(sl.c, from + (to - from) * i / steps, r);
        i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
      }
      for (var i = steps; i >= 0; i--) {
        final q = p(sl.c, from + (to - from) * i / steps, r, depth);
        path.lineTo(q.dx, q.dy);
      }
      path.close();
      final b = path.getBounds();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: back
                ? [Color.lerp(c, Colors.black, 0.45)!, Color.lerp(c, Colors.black, 0.25)!]
                : [Color.lerp(c, Colors.black, 0.12)!, Color.lerp(c, Colors.black, 0.38)!],
          ).createShader(b),
      );
    }
  }

  /// The flat end of a section, where it meets the next one.
  void _end(
    Canvas canvas,
    _Slice sl,
    double angle,
    double inner,
    double outer,
    double depth,
    Offset Function(Offset, double, double, [double]) p,
  ) {
    final path = Path()
      ..moveTo(p(sl.c, angle, outer).dx, p(sl.c, angle, outer).dy)
      ..lineTo(p(sl.c, angle, inner).dx, p(sl.c, angle, inner).dy)
      ..lineTo(p(sl.c, angle, inner, depth).dx, p(sl.c, angle, inner, depth).dy)
      ..lineTo(p(sl.c, angle, outer, depth).dx, p(sl.c, angle, outer, depth).dy)
      ..close();
    canvas.drawPath(path, Paint()..color = Color.lerp(sl.section.color, Colors.black, 0.3)!);
  }

  /// Parts of [a0, a1] inside the half turn starting at [from] (0 = front, pi = back).
  List<(double, double)> _visible(double a0, double a1, double from) {
    final out = <(double, double)>[];
    // check this turn and its neighbours, as the slice angles may run past 2π
    for (var k = -2; k <= 2; k++) {
      final lo = from + k * 2 * pi;
      final hi = lo + pi;
      final s = max(a0, lo);
      final e = min(a1, hi);
      if (e > s) out.add((s, e));
    }
    return out;
  }

  void _labels(
    Canvas canvas,
    Size size,
    List<_Slice> slices,
    Offset center,
    double outer,
    Offset Function(Offset, double, double, [double]) p,
  ) {
    for (final sl in slices) {
      final mid = sl.mid;
      final right = cos(mid) >= 0;
      final anchor = p(sl.c, mid, outer * 0.92);
      final elbow = p(sl.c, mid, outer * 1.12);
      final title = TextPainter(
        text: TextSpan(
          text: sl.section.label.toUpperCase(),
          style: TextStyle(fontFamily: 'Manrope', fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: sl.section.color),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final value = TextPainter(
        text: TextSpan(
          text: '${(sl.section.fraction * 100).round()}%',
          style: TextStyle(fontFamily: 'Manrope', fontSize: 22, fontWeight: FontWeight.w800, color: labelColor, height: 1.0),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final w = max(title.width, value.width);
      // The label sits on the leader line, above the ring for the back half and below it for the
      // front half, toward its own side, so it never covers the ring.
      final front = sin(mid) > 0;
      final ringTop = center.dy - outer * tilt;
      final ringBottom = center.dy + outer * tilt + outer * 0.24 + outer * 0.1;
      final y = front
          ? min(size.height - 2, ringBottom + title.height + value.height + 4)
          : max(title.height + value.height + 4, ringTop - 6);
      double from, to;
      if (right) {
        to = min(size.width - 2, max(elbow.dx, center.dx + outer * 0.55) + w + 6);
        from = to - w - 6;
      } else {
        from = max(2, min(elbow.dx, center.dx - outer * 0.55) - w - 6);
        to = from + w + 6;
      }
      final line = Paint()
        ..color = labelColor.withValues(alpha: 0.45)
        ..strokeWidth = 1;
      final knee = Offset(right ? from : to, y);

      canvas.drawLine(anchor, knee, line);
      canvas.drawLine(Offset(from, y), Offset(to, y), line);
      canvas.drawCircle(anchor, 2.2, Paint()..color = labelColor.withValues(alpha: 0.6));
      final textX = right ? to - w : from;
      final top = y - value.height - title.height - 3;
      title.paint(canvas, Offset(right ? textX + w - title.width : textX, top));
      value.paint(canvas, Offset(right ? textX + w - value.width : textX, top + title.height));
    }
  }

  @override
  bool shouldRepaint(covariant Ring3DPainter old) =>
      old.labelColor != labelColor ||
      old.emptyColor != emptyColor ||
      old.sections.length != sections.length ||
      [
        for (var i = 0; i < sections.length; i++)
          old.sections[i].fraction != sections[i].fraction || old.sections[i].color != sections[i].color,
      ].any((x) => x);
}

class _Slice {
  _Slice(this.section, this.a0, this.a1, this.c);
  final RingSection section;
  final double a0, a1;
  final Offset c;
  double get mid => (a0 + a1) / 2;
}
