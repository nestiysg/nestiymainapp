import 'dart:math';

import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// In-stock-vs-low-stock donut with a centered "In Stock N%" readout.
/// Same CustomPainter dual-arc technique as FinanceSummaryDonutChart.
class GrocerySummaryDonutChart extends StatelessWidget {
  const GrocerySummaryDonutChart({
    super.key,
    required this.totalItems,
    required this.lowStockItems,
  });

  final int totalItems;
  final int lowStockItems;

  static const double _size = 148;

  @override
  Widget build(BuildContext context) {
    final inStock = (totalItems - lowStockItems).clamp(0, totalItems);
    final inStockFraction = totalItems > 0 ? inStock / totalItems : 0.0;
    final lowStockFraction = totalItems > 0 ? lowStockItems / totalItems : 0.0;
    final inStockPercent = inStockFraction * 100;

    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(_size, _size),
            painter: _DonutPainter(
              inStockFraction: inStockFraction,
              lowStockFraction: lowStockFraction,
              trackColor: AppTheme.backgroundColor,
              inStockColor: AppTheme.primaryColor,
              lowStockColor: AppTheme.accentColor,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'IN STOCK',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppTheme.greyColor,
                ),
              ),
              Text(
                '${inStockPercent.round()}%',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.inStockFraction,
    required this.lowStockFraction,
    required this.trackColor,
    required this.inStockColor,
    required this.lowStockColor,
  });

  final double inStockFraction;
  final double lowStockFraction;
  final Color trackColor;
  final Color inStockColor;
  final Color lowStockColor;

  static const double _strokeWidth = 22;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - _strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    const start = -pi / 2;
    final inStockSweep = inStockFraction * 2 * pi;
    final lowStockSweep = lowStockFraction * 2 * pi;

    if (inStockSweep > 0) {
      final inStockPaint = Paint()
        ..color = inStockColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth;
      canvas.drawArc(rect, start, inStockSweep, false, inStockPaint);
    }

    if (lowStockSweep > 0) {
      final lowStockPaint = Paint()
        ..color = lowStockColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth;
      canvas.drawArc(
        rect,
        start + inStockSweep,
        lowStockSweep,
        false,
        lowStockPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.inStockFraction != inStockFraction ||
      oldDelegate.lowStockFraction != lowStockFraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.inStockColor != inStockColor ||
      oldDelegate.lowStockColor != lowStockColor;
}
