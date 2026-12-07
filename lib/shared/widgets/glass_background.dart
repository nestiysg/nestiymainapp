import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// The calm background behind the glassy cards (owner, Dec 2026): the page
/// colour with a faint green-grey glow at the top left (dark) or a light mint
/// tint (light). No vivid colours.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final glow = AppTheme.isDark ? const Color(0xFF2F5A43).withValues(alpha: 0.45) : const Color(0xFFD9EFE2);
    final side = AppTheme.isDark ? const Color(0xFF34403A).withValues(alpha: 0.30) : const Color(0xFFE6EEE9);
    return Stack(
      children: [
        // The page colour itself, always (a BoxDecoration ignores its colour once it has a
        // gradient, so without this a transparent page behind showed black, Dec 2026).
        Positioned.fill(child: ColoredBox(color: AppTheme.backgroundColor)),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                gradient: RadialGradient(
                  center: const Alignment(-1.1, -1.05),
                  radius: 1.1,
                  colors: [glow, AppTheme.backgroundColor.withValues(alpha: 0)],
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(1.2, 0.1),
                    radius: 0.9,
                    colors: [side, AppTheme.backgroundColor.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
