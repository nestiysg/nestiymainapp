import 'dart:math';

import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Income-vs-expense donut with a centered "Saved N%" readout.
/// Flutter has no built-in dual-arc donut indicator, so this mirrors
/// the design's SVG stroke-dasharray technique with a CustomPainter.
class FinanceSummaryDonutChart extends StatelessWidget {
  const FinanceSummaryDonutChart({
    super.key,
    required this.income,
    required this.expense,
    required this.savedPercent,
  });

  final double income;
  final double expense;
  final double savedPercent;

  static const double _size = 148;

  @override
  Widget build(BuildContext context) {
    final total = income + expense;
    final incomeFraction = total > 0 ? income / total : 0.0;
    final expenseFraction = total > 0 ? expense / total : 0.0;

    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(_size, _size),
            painter: _DonutPainter(
              incomeFraction: incomeFraction,
              expenseFraction: expenseFraction,
              trackColor: AppTheme.backgroundColor,
              incomeColor: AppTheme.primaryColor,
              expenseColor: AppTheme.accentColor,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'SAVED',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppTheme.greyColor,
                ),
              ),
              Text(
                '${savedPercent.round()}%',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textColor,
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
    required this.incomeFraction,
    required this.expenseFraction,
    required this.trackColor,
    required this.incomeColor,
    required this.expenseColor,
  });

  final double incomeFraction;
  final double expenseFraction;
  final Color trackColor;
  final Color incomeColor;
  final Color expenseColor;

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
    final incomeSweep = incomeFraction * 2 * pi;
    final expenseSweep = expenseFraction * 2 * pi;

    if (incomeSweep > 0) {
      final incomePaint = Paint()
        ..color = incomeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth;
      canvas.drawArc(rect, start, incomeSweep, false, incomePaint);
    }

    if (expenseSweep > 0) {
      final expensePaint = Paint()
        ..color = expenseColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth;
      canvas.drawArc(
        rect,
        start + incomeSweep,
        expenseSweep,
        false,
        expensePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.incomeFraction != incomeFraction ||
      oldDelegate.expenseFraction != expenseFraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.incomeColor != incomeColor ||
      oldDelegate.expenseColor != expenseColor;
}
