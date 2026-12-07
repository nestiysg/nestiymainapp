import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/app_theme.dart';

class GlassTab {
  const GlassTab({required this.label, required this.assetPath});

  final String label;
  final String assetPath;
}

/// The floating glass tab bar (owner, Dec 2026, like WhatsApp's): a frosted
/// pill over the content (which scrolls behind it, blurred), with a darker
/// highlight that slides to the chosen tab with a little spring. Drag along
/// the bar to move the highlight; let go to open that tab.
class GlassTabBar extends StatefulWidget {
  const GlassTabBar({super.key, required this.tabs, required this.selected, required this.onSelect});

  final List<GlassTab> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  static const height = 64.0;

  @override
  State<GlassTabBar> createState() => _GlassTabBarState();
}

class _GlassTabBarState extends State<GlassTabBar> {
  // While dragging: where the highlight's centre is (in the bar), else null.
  double? _dragX;

  int _indexAt(double x, double itemWidth) => (x / itemWidth).floor().clamp(0, widget.tabs.length - 1);

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom > 0 ? bottom : 12),
      child: Container(
        height: GlassTabBar.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: dark ? 0.45 : 0.12), blurRadius: 24, offset: const Offset(0, 8)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: dark
                      ? [Colors.white.withValues(alpha: 0.16), Colors.white.withValues(alpha: 0.07)]
                      : [Colors.white.withValues(alpha: 0.85), Colors.white.withValues(alpha: 0.62)],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: dark ? 0.18 : 0.9)),
              ),
              child: LayoutBuilder(
                builder: (context, c) {
                  final itemWidth = c.maxWidth / widget.tabs.length;
                  final dragging = _dragX != null;
                  final pillLeft = dragging
                      ? (_dragX! - itemWidth / 2).clamp(0.0, c.maxWidth - itemWidth)
                      : widget.selected * itemWidth;
                  final active = dragging ? _indexAt(_dragX!, itemWidth) : widget.selected;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) => widget.onSelect(_indexAt(d.localPosition.dx, itemWidth)),
                    onHorizontalDragStart: (d) => setState(() => _dragX = d.localPosition.dx),
                    onHorizontalDragUpdate: (d) => setState(() => _dragX = d.localPosition.dx),
                    onHorizontalDragEnd: (_) {
                      final i = _indexAt(_dragX ?? 0, itemWidth);
                      setState(() => _dragX = null);
                      widget.onSelect(i);
                    },
                    onHorizontalDragCancel: () => setState(() => _dragX = null),
                    child: Stack(
                      children: [
                        // The highlight that slides between tabs.
                        AnimatedPositioned(
                          duration: dragging ? Duration.zero : const Duration(milliseconds: 420),
                          curve: Curves.easeOutBack,
                          left: pillLeft + 4,
                          width: itemWidth - 8,
                          top: 4,
                          bottom: 4,
                          child: AnimatedScale(
                            duration: const Duration(milliseconds: 200),
                            scale: dragging ? 1.06 : 1,
                            child: DecoratedBox(
                              key: const Key('glass-tab-highlight'),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                color: dark ? Colors.black.withValues(alpha: 0.38) : AppTheme.primaryColor.withValues(alpha: 0.16),
                                border: Border.all(color: Colors.white.withValues(alpha: dark ? 0.06 : 0.7)),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            for (var i = 0; i < widget.tabs.length; i++)
                              Expanded(
                                child: _TabItem(tab: widget.tabs[i], active: i == active),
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

class _TabItem extends StatelessWidget {
  const _TabItem({required this.tab, required this.active});

  final GlassTab tab;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? (AppTheme.isDark ? Colors.white : AppTheme.darkGreenColor) : AppTheme.greyColor;
    return Semantics(
      button: true,
      selected: active,
      label: tab.label,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            scale: active ? 1.12 : 1,
            child: SvgPicture.asset(
              tab.assetPath,
              width: 22,
              height: 22,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tab.label,
            maxLines: 1,
            style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w700 : FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
