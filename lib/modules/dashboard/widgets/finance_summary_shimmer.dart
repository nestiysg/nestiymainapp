import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Loading placeholder for the Finances summary card.
class FinanceSummaryShimmer extends StatelessWidget {
  const FinanceSummaryShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _ShimmerBox(width: 90, height: 20, radius: 6),
              _ShimmerBox(width: 52, height: 14, radius: 6),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ShimmerBox(width: double.infinity, height: 38, radius: 12),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        _ShimmerBox(width: 80, height: 12),
                        SizedBox(height: 6),
                        _ShimmerBox(width: 110, height: 20),
                        SizedBox(height: 16),
                        _ShimmerBox(width: 80, height: 12),
                        SizedBox(height: 6),
                        _ShimmerBox(width: 110, height: 20),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  const _ShimmerBox(width: 148, height: 148, radius: 74),
                ],
              ),
              const SizedBox(height: 18),
              const _ShimmerBox(width: double.infinity, height: 62, radius: 14),
              const SizedBox(height: 8),
              const _ShimmerBox(width: double.infinity, height: 62, radius: 14),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShimmerBox extends StatefulWidget {
  const _ShimmerBox({
    required this.width,
    required this.height,
    this.radius = 8,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final start = -1.0 + (_controller.value * 2.0);
        final end = start + 1.0;

        return ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(start, 0),
            end: Alignment(end, 0),
            colors: [
              AppTheme.dividerColor,
              AppTheme.greyTint2,
              AppTheme.dividerColor,
            ],
            stops: const [0.1, 0.45, 0.9],
          ).createShader(bounds),
          blendMode: BlendMode.srcATop,
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: AppTheme.dividerColor,
              borderRadius: BorderRadius.circular(widget.radius),
            ),
          ),
        );
      },
    );
  }
}
