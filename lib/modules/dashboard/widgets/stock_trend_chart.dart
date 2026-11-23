import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../api/grocery_api.dart';

/// The share of the grocery list that was stocked each day of the last 30 days (the owner's
/// example, Nov 2026): a glowing light-green curve with a soft green fill on a dark grid, today's
/// point ringed. Touch the graph to read a day. Days before anything was recorded are left out.
class StockTrendChart extends StatefulWidget {
  const StockTrendChart({super.key, required this.days});

  final List<StockDay> days;

  /// The trend's colours: light green, with a deeper green for the fill.
  static const lineLight = Color(0xFFB9F6C6);
  static const line = Color(0xFF6EE39A);
  static const fill = Color(0xFF3CCB78);

  @override
  State<StockTrendChart> createState() => _StockTrendChartState();
}

class _StockTrendChartState extends State<StockTrendChart> {
  int? _selected;

  List<StockDay> get _days => widget.days;
  int get _firstKnown => _days.indexWhere((d) => d.percent != null);

  void _select(Offset local, double width) {
    final first = _firstKnown;
    if (first < 0 || _days.length < 2) return;
    final i = ((local.dx - _ChartPainter.left) / (width - _ChartPainter.left - _ChartPainter.right) * (_days.length - 1)).round();
    setState(() => _selected = i.clamp(first, _days.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final first = _firstKnown;
    final today = _days.isEmpty ? null : _days.last.percent;
    final start = first < 0 ? null : _days[first].percent;
    final change = today != null && start != null && first < _days.length - 1 ? today - start : null;
    final shown = _selected != null ? _days[_selected!] : null;
    const white = Colors.white;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF26313A), Color(0xFF1C252C)],
        ),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shown == null ? 'STOCKED TODAY' : 'STOCKED ON ${DateFormat('d MMM').format(shown.date).toUpperCase()}',
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: StockTrendChart.line),
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        text: _pct((shown ?? (_days.isEmpty ? null : _days.last))?.percent),
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: white, height: 1.05),
                        children: [
                          if ((shown ?? (_days.isEmpty ? null : _days.last))?.total case final t? when t > 0)
                            TextSpan(
                              text: '  ${(shown ?? _days.last).inStock} of $t items',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: white.withValues(alpha: 0.6)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (change != null && shown == null) _ChangeChip(change: change, since: first == 0 ? 'in 30 days' : 'since ${DateFormat('d MMM').format(_days[first].date)}'),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, box) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _select(d.localPosition, box.maxWidth),
              onHorizontalDragStart: (d) => _select(d.localPosition, box.maxWidth),
              onHorizontalDragUpdate: (d) => _select(d.localPosition, box.maxWidth),
              onHorizontalDragEnd: (_) => setState(() => _selected = null),
              onTapUp: (_) => Future.delayed(const Duration(seconds: 2), () {
                if (mounted) setState(() => _selected = null);
              }),
              child: CustomPaint(
                size: Size(box.maxWidth, 150),
                painter: _ChartPainter(days: _days, selected: _selected),
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (_days.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: _ChartPainter.left, right: _ChartPainter.right),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _axis(DateFormat('d MMM').format(_days.first.date)),
                  _axis(DateFormat('d MMM').format(_days[_days.length ~/ 2].date)),
                  _axis('Today'),
                ],
              ),
            ),
          if (first < 0 || first >= _days.length - 1) ...[
            const SizedBox(height: 6),
            Text(
              'Eggi started keeping this graph today. It fills in day by day.',
              style: TextStyle(fontSize: 11.5, color: white.withValues(alpha: 0.6)),
            ),
          ],
        ],
      ),
    );
  }

  static String _pct(double? p) => p == null ? '–' : '${p.round()}%';

  Widget _axis(String t) => Text(t, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.55)));
}

class _ChangeChip extends StatelessWidget {
  const _ChangeChip({required this.change, required this.since});
  final double change;

  /// "in 30 days", or "since 16 Nov" while the graph is younger than that.
  final String since;

  @override
  Widget build(BuildContext context) {
    final up = change >= 0;
    final color = up ? StockTrendChart.line : const Color(0xFFFF8A80);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(up ? Icons.trending_up_rounded : Icons.trending_down_rounded, size: 15, color: color),
          const SizedBox(width: 4),
          Text(
            '${up ? '+' : '−'}${change.abs().round()}% $since',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({required this.days, this.selected});

  final List<StockDay> days;
  final int? selected;

  // Room for the 0 / 50 / 100% labels on the left.
  static const double left = 30;
  static const double right = 6;
  static const double top = 8;
  static const double bottom = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width - left - right;
    final h = size.height - top - bottom;
    double x(int i) => left + (days.length < 2 ? w : w * i / (days.length - 1));
    double y(double p) => top + h * (1 - p.clamp(0, 100) / 100);

    // Grid: 6 columns, 4 rows, faint.
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (var i = 0; i <= 6; i++) {
      final gx = left + w * i / 6;
      canvas.drawLine(Offset(gx, top), Offset(gx, top + h), grid);
    }
    for (var i = 0; i <= 4; i++) {
      final gy = top + h * i / 4;
      canvas.drawLine(Offset(left, gy), Offset(left + w, gy), grid);
    }
    for (final p in [100, 50, 0]) {
      final tp = TextPainter(
        text: TextSpan(
          text: '$p%',
          style: TextStyle(fontFamily: 'Manrope', fontSize: 9.5, color: Colors.white.withValues(alpha: 0.45)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y(p.toDouble()) - tp.height / 2));
    }

    final pts = <Offset>[
      for (var i = 0; i < days.length; i++)
        if (days[i].percent != null) Offset(x(i), y(days[i].percent!)),
    ];
    if (pts.isEmpty) return;
    if (pts.length == 1) {
      _ringDot(canvas, pts.single);
      return;
    }

    final curve = _smooth(pts);
    // Soft green fill under the curve, fading down.
    final area = Path.from(curve)
      ..lineTo(pts.last.dx, top + h)
      ..lineTo(pts.first.dx, top + h)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, top),
          Offset(0, top + h),
          [
            StockTrendChart.fill.withValues(alpha: 0.55),
            StockTrendChart.fill.withValues(alpha: 0.18),
            StockTrendChart.fill.withValues(alpha: 0.0),
          ],
          const [0, 0.55, 1],
        ),
    );
    // Glow, then the line itself (lighter to the right, toward today).
    canvas.drawPath(
      curve,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = StockTrendChart.line.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      curve,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(Offset(pts.first.dx, 0), Offset(pts.last.dx, 0), [StockTrendChart.line, StockTrendChart.lineLight]),
    );

    if (selected != null && days[selected!].percent != null) {
      final px = x(selected!);
      canvas.drawLine(
        Offset(px, top),
        Offset(px, top + h),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..strokeWidth = 1,
      );
      _ringDot(canvas, Offset(px, y(days[selected!].percent!)));
    } else {
      _ringDot(canvas, pts.last);
    }
  }

  /// A white point with a glowing ring around it, as in the example.
  void _ringDot(Canvas canvas, Offset c) {
    canvas.drawCircle(
      c,
      11,
      Paint()
        ..color = StockTrendChart.lineLight.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(
      c,
      8,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.85),
    );
    canvas.drawCircle(c, 3.5, Paint()..color = Colors.white);
  }

  /// A smooth curve through the points that never overshoots them (monotone cubic,
  /// Fritsch–Carlson), so a flat week stays flat and nothing goes past 0% or 100%.
  static Path _smooth(List<Offset> p) {
    final n = p.length;
    final d = List<double>.generate(n - 1, (i) => (p[i + 1].dy - p[i].dy) / max(1e-6, p[i + 1].dx - p[i].dx));
    final m = List<double>.filled(n, 0);
    m[0] = d[0];
    m[n - 1] = d[n - 2];
    for (var i = 1; i < n - 1; i++) {
      m[i] = d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2;
    }
    for (var i = 0; i < n - 1; i++) {
      if (d[i] == 0) {
        m[i] = 0;
        m[i + 1] = 0;
        continue;
      }
      final a = m[i] / d[i], b = m[i + 1] / d[i];
      final s = a * a + b * b;
      if (s > 9) {
        final t = 3 / sqrt(s);
        m[i] = t * a * d[i];
        m[i + 1] = t * b * d[i];
      }
    }
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    for (var i = 0; i < n - 1; i++) {
      final dx = (p[i + 1].dx - p[i].dx) / 3;
      path.cubicTo(p[i].dx + dx, p[i].dy + m[i] * dx, p[i + 1].dx - dx, p[i + 1].dy - m[i + 1] * dx, p[i + 1].dx, p[i + 1].dy);
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _ChartPainter old) => old.selected != selected || old.days != days;
}
