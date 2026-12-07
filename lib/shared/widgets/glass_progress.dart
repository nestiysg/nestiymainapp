import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// A progress bar for the glassy look: a soft track and a fill that fades
/// in from [color] (or runs through [colors]).
class GlassProgress extends StatelessWidget {
  const GlassProgress({super.key, required this.value, this.color, this.colors, this.height = 6});

  final double value;
  final Color? color;
  final List<Color>? colors;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.primaryColor;
    final fill = colors ?? [c.withValues(alpha: 0.6), c];
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: AppTheme.glassTrack)),
            FractionallySizedBox(
              widthFactor: value.clamp(0, 1).toDouble(),
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: fill),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
