import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../theme/app_theme.dart';

/// A square tinted button for a page header (Dashboard, Groups), with an optional count badge.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({super.key, this.icon, this.assetPath, this.tooltip, this.badge = 0, required this.onTap})
    : assert(icon != null || assetPath != null);

  final IconData? icon;
  final String? assetPath;
  final String? tooltip;

  /// A small red count in the corner (e.g. items on the shopping list).
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final button = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: AppTheme.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: icon != null ? Icon(icon, color: AppTheme.primaryColor, size: 22) : SvgPicture.asset(assetPath!, height: 24, width: 24),
        ),
      ),
    );
    final withBadge = badge <= 0
        ? button
        : Stack(
            clipBehavior: Clip.none,
            children: [
              button,
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppTheme.backgroundColor, width: 1.5),
                  ),
                  child: Text(
                    badge > 99 ? '99+' : '$badge',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          );
    return tooltip == null ? withBadge : Tooltip(message: tooltip!, child: withBadge);
  }
}
