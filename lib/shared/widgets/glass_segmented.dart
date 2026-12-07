import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// A frosted glass choice bar (owner, Dec 2026, like the tab bar): the
/// glossy green highlight slides to the chosen option with a little spring,
/// and follows a drag along the bar; let go to choose there.
class GlassSegmented extends StatefulWidget {
  const GlassSegmented({super.key, required this.labels, required this.selected, required this.onSelect, this.height = 38});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  final double height;

  @override
  State<GlassSegmented> createState() => _GlassSegmentedState();
}

class _GlassSegmentedState extends State<GlassSegmented> {
  double? _dragX;

  int _indexAt(double x, double w) => (x / w).floor().clamp(0, widget.labels.length - 1);

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark;
    const radius = 16.0;
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(color: dark ? const Color(0xFF3B423E) : Colors.white, spreadRadius: 1),
          if (!dark) BoxShadow(color: const Color(0xFF1E5032).withValues(alpha: 0.07), blurRadius: 18, offset: const Offset(0, 6)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? [const Color(0xFF2D332F).withValues(alpha: 0.94), const Color(0xFF252B28).withValues(alpha: 0.94)]
                    : [Colors.white.withValues(alpha: 0.9), Colors.white.withValues(alpha: 0.65)],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth / widget.labels.length;
                  final dragging = _dragX != null;
                  final left = dragging ? (_dragX! - w / 2).clamp(0.0, c.maxWidth - w) : widget.selected * w;
                  final active = dragging ? _indexAt(_dragX!, w) : widget.selected;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) => widget.onSelect(_indexAt(d.localPosition.dx, w)),
                    onHorizontalDragStart: (d) => setState(() => _dragX = d.localPosition.dx),
                    onHorizontalDragUpdate: (d) => setState(() => _dragX = d.localPosition.dx),
                    onHorizontalDragEnd: (_) {
                      final i = _indexAt(_dragX ?? 0, w);
                      setState(() => _dragX = null);
                      if (i != widget.selected) widget.onSelect(i);
                    },
                    onHorizontalDragCancel: () => setState(() => _dragX = null),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AnimatedPositioned(
                          duration: dragging ? Duration.zero : const Duration(milliseconds: 420),
                          curve: Curves.easeOutBack,
                          left: left,
                          width: w,
                          top: 0,
                          bottom: 0,
                          child: AnimatedScale(
                            duration: const Duration(milliseconds: 200),
                            scale: dragging ? 1.05 : 1,
                            child: DecoratedBox(
                              key: const Key('glass-segment-highlight'),
                              decoration: BoxDecoration(
                                gradient: AppTheme.selectedGloss,
                                borderRadius: BorderRadius.circular(radius - 4),
                                boxShadow: AppTheme.greenGlow,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            for (var i = 0; i < widget.labels.length; i++)
                              Expanded(
                                child: Semantics(
                                  button: true,
                                  selected: i == active,
                                  child: Center(
                                    child: AnimatedDefaultTextStyle(
                                      duration: const Duration(milliseconds: 200),
                                      style: TextStyle(
                                        fontFamily: 'Manrope',
                                        fontSize: 12.5,
                                        fontWeight: i == active ? FontWeight.w800 : FontWeight.w600,
                                        color: i == active ? Colors.white : AppTheme.greyColor,
                                      ),
                                      child: Text(widget.labels[i], maxLines: 1),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
