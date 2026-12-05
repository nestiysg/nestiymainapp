import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../api/grocery_api.dart';
import '../../../theme/app_theme.dart';

/// The share of the grocery list that was stocked each day of the last 30 days (the owner's
/// example, Nov 2026): a glowing light-green curve with a soft green fill on a grid, today's
/// point ringed. A near-white panel in the light theme, a dark one in the dark theme. Touch the graph to read a day. Days before anything was recorded are left out.
/// Under it (website v147), bars of how many items were stocked each day, so the stocking days and
/// numbers show; touching either graph reads the same day in both.
class StockTrendChart extends StatefulWidget {
  const StockTrendChart({super.key, required this.days});

  final List<StockDay> days;

  @override
  State<StockTrendChart> createState() => _StockTrendChartState();
}

/// The graph's colours for the light or dark theme (the same layout and greens in both).
class _Look {
  const _Look({
    required this.panel,
    required this.border,
    required this.text,
    required this.muted,
    required this.grid,
    required this.axis,
    required this.line,
    required this.lineEnd,
    required this.fill,
    required this.fillAlpha,
    required this.glowAlpha,
    required this.dot,
    required this.dotRing,
    required this.label,
    required this.down,
    required this.shadow,
  });

  final List<Color> panel;
  final Color border, text, muted, grid, axis, line, lineEnd, fill, dot, dotRing, label, down;
  final double fillAlpha, glowAlpha, shadow;

  static const dark = _Look(
    panel: [Color(0xFF26313A), Color(0xFF1C252C)],
    border: Color(0x00000000),
    text: Colors.white,
    muted: Color(0x99FFFFFF),
    grid: Color(0x12FFFFFF),
    axis: Color(0x73FFFFFF),
    line: Color(0xFF6EE39A),
    lineEnd: Color(0xFFB9F6C6),
    fill: Color(0xFF3CCB78),
    fillAlpha: 0.55,
    glowAlpha: 0.35,
    dot: Colors.white,
    dotRing: Color(0xD9FFFFFF),
    label: Color(0xFF6EE39A),
    down: Color(0xFFFF8A80),
    shadow: 0.12,
  );

  static const light = _Look(
    panel: [Color(0xFFFFFFFF), Color(0xFFF0FAF3)],
    border: Color(0x2643A047),
    text: Color(0xFF1B2A22),
    muted: Color(0xFF6B7A72),
    grid: Color(0x0F000000),
    axis: Color(0x66000000),
    line: Color(0xFF3FC173),
    lineEnd: Color(0xFF86DFA6),
    fill: Color(0xFF5FD38A),
    fillAlpha: 0.38,
    glowAlpha: 0.28,
    dot: Color(0xFF3FC173),
    dotRing: Color(0xFF3FC173),
    label: Color(0xFF2E9E5B),
    down: Color(0xFFE5534B),
    shadow: 0.06,
  );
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
    final look = AppTheme.isDark ? _Look.dark : _Look.light;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: look.panel),
        border: Border.all(color: look.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: look.shadow),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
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
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: look.label),
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        text: _pct((shown ?? (_days.isEmpty ? null : _days.last))?.percent),
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: look.text, height: 1.05),
                        children: [
                          if ((shown ?? (_days.isEmpty ? null : _days.last))?.total case final t? when t > 0)
                            TextSpan(
                              text: '  ${(shown ?? _days.last).inStock} of $t items',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: look.muted),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (change != null && shown == null)
                _ChangeChip(
                  look: look,
                  change: change,
                  since: first == 0 ? 'in 30 days' : 'since ${DateFormat('d MMM').format(_days[first].date)}',
                ),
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
                painter: _ChartPainter(days: _days, selected: _selected, look: look),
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
                  _axis(DateFormat('d MMM').format(_days.first.date), look),
                  _axis(DateFormat('d MMM').format(_days[_days.length ~/ 2].date), look),
                  _axis('Today', look),
                ],
              ),
            ),
          if (_days.any((d) => d.restocked != null)) _restocks(look),
          if (first < 0 || first >= _days.length - 1) ...[
            const SizedBox(height: 6),
            Text('Nestiy started keeping this graph today. It fills in day by day.', style: TextStyle(fontSize: 11.5, color: look.muted)),
          ],
        ],
      ),
    );
  }

  static String _pct(double? p) => p == null ? '–' : '${p.round()}%';

  /// "ITEMS STOCKED": a bar for each day with how many items were stocked that day.
  Widget _restocks(_Look look) {
    final shown = _selected != null ? _days[_selected!] : null;
    final sum = _days.fold<int>(0, (n, d) => n + (d.restocked ?? 0));
    final shopDays = _days.where((d) => (d.restocked ?? 0) > 0).length;
    final String heading, value, note;
    if (shown != null) {
      final n = shown.restocked ?? 0;
      heading = 'STOCKED ON ${DateFormat('d MMM').format(shown.date).toUpperCase()}';
      value = '$n';
      note = n == 1 ? 'item' : 'items';
    } else {
      heading = 'ITEMS STOCKED';
      value = '$sum';
      note = '${sum == 1 ? 'item' : 'items'} on $shopDays ${shopDays == 1 ? 'day' : 'days'}';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Container(height: 1, color: look.grid),
        const SizedBox(height: 12),
        Text(
          heading,
          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: look.label),
        ),
        const SizedBox(height: 2),
        Text.rich(
          TextSpan(
            text: value,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: look.text, height: 1.05),
            children: [
              TextSpan(
                text: '  $note',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: look.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) => GestureDetector(
            key: const ValueKey('restock-bars'),
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _selectAny(d.localPosition, box.maxWidth),
            onHorizontalDragStart: (d) => _selectAny(d.localPosition, box.maxWidth),
            onHorizontalDragUpdate: (d) => _selectAny(d.localPosition, box.maxWidth),
            onHorizontalDragEnd: (_) => setState(() => _selected = null),
            onTapUp: (_) => Future.delayed(const Duration(seconds: 2), () {
              if (mounted) setState(() => _selected = null);
            }),
            child: CustomPaint(
              size: Size(box.maxWidth, 90),
              painter: _BarsPainter(days: _days, selected: _selected, look: look),
            ),
          ),
        ),
      ],
    );
  }

  /// Any day can be read on the bars (also before the % graph started).
  void _selectAny(Offset local, double width) {
    if (_days.length < 2) return;
    final i = ((local.dx - _ChartPainter.left) / (width - _ChartPainter.left - _ChartPainter.right) * (_days.length - 1)).round();
    setState(() => _selected = i.clamp(0, _days.length - 1));
  }

  Widget _axis(String t, _Look look) => Text(t, style: TextStyle(fontSize: 11, color: look.muted));
}

class _ChangeChip extends StatelessWidget {
  const _ChangeChip({required this.look, required this.change, required this.since});
  final _Look look;
  final double change;

  /// "in 30 days", or "since 16 Nov" while the graph is younger than that.
  final String since;

  @override
  Widget build(BuildContext context) {
    final up = change >= 0;
    final color = up ? look.label : look.down;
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
  _ChartPainter({required this.days, this.selected, required this.look});

  final List<StockDay> days;
  final int? selected;
  final _Look look;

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
      ..color = look.grid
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
          style: TextStyle(fontFamily: 'Manrope', fontSize: 9.5, color: look.axis),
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
          [look.fill.withValues(alpha: look.fillAlpha), look.fill.withValues(alpha: look.fillAlpha / 3), look.fill.withValues(alpha: 0.0)],
          const [0, 0.55, 1],
        ),
    );
    // Glow, then the line itself (lighter to the right, toward today).
    canvas.drawPath(
      curve,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = look.line.withValues(alpha: look.glowAlpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      curve,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(Offset(pts.first.dx, 0), Offset(pts.last.dx, 0), [look.line, look.lineEnd]),
    );

    if (selected != null && days[selected!].percent != null) {
      final px = x(selected!);
      canvas.drawLine(
        Offset(px, top),
        Offset(px, top + h),
        Paint()
          ..color = look.axis
          ..strokeWidth = 1,
      );
      _ringDot(canvas, Offset(px, y(days[selected!].percent!)));
    } else {
      _ringDot(canvas, pts.last);
    }
  }

  /// A point with a glowing ring around it, as in the example (white on dark, green on light).
  void _ringDot(Canvas canvas, Offset c) {
    canvas.drawCircle(
      c,
      11,
      Paint()
        ..color = look.lineEnd.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(
      c,
      8,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = look.dotRing,
    );
    canvas.drawCircle(c, 3.5, Paint()..color = look.dot);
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
  bool shouldRepaint(covariant _ChartPainter old) => old.selected != selected || old.days != days || old.look != look;
}

/// Bars of the items stocked each day, lined up with the graph above (same left/right edges);
/// the count over each bar where there's room, the touched day highlighted.
class _BarsPainter extends CustomPainter {
  _BarsPainter({required this.days, this.selected, required this.look});

  final List<StockDay> days;
  final int? selected;
  final _Look look;

  @override
  void paint(Canvas canvas, Size size) {
    const left = _ChartPainter.left, right = _ChartPainter.right, top = 14.0, bottom = 2.0;
    final w = size.width - left - right;
    final h = size.height - top - bottom;
    final n = days.length;
    if (n == 0) return;
    final most = days.fold<int>(0, (m, d) => max(m, d.restocked ?? 0));
    final slot = n < 2 ? w : w / (n - 1);
    final barW = max(3.0, min(14.0, slot * 0.62));
    final base = top + h;
    canvas.drawLine(
      Offset(left, base),
      Offset(left + w, base),
      Paint()
        ..color = look.grid
        ..strokeWidth = 1,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: '0',
        style: TextStyle(fontFamily: 'Manrope', fontSize: 9.5, color: look.axis),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(0, base - tp.height / 2));
    if (most == 0) return;
    for (var i = 0; i < n; i++) {
      final v = days[i].restocked ?? 0;
      if (v <= 0) continue;
      final cx = left + (n < 2 ? w : w * i / (n - 1));
      final bh = max(3.0, h * v / most);
      final on = selected == i;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(cx - barW / 2, base - bh, barW, bh),
        topLeft: const Radius.circular(3),
        topRight: const Radius.circular(3),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, base - bh), Offset(0, base), [
            on ? look.lineEnd : look.line,
            (on ? look.lineEnd : look.fill).withValues(alpha: 0.35),
          ]),
      );
      // the count over the bar (every bar when there's room, else only the touched one)
      if (on || slot >= 9) {
        final label = TextPainter(
          text: TextSpan(
            text: '$v',
            style: TextStyle(fontFamily: 'Manrope', fontSize: on ? 11 : 9, fontWeight: FontWeight.w700, color: on ? look.text : look.muted),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        label.paint(canvas, Offset(cx - label.width / 2, base - bh - label.height - 1));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter old) => old.selected != selected || old.days != days || old.look != look;
}
