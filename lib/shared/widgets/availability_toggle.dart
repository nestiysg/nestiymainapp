import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Available / Not available, the only stock state an item has in the app (owner, Nov 2026).
/// Tap to switch; [onChanged] null shows it without switching.
class AvailabilityToggle extends StatelessWidget {
  const AvailabilityToggle({super.key, required this.available, this.onChanged, this.compact = false});

  final bool available;
  final ValueChanged<bool>? onChanged;

  /// A smaller pill for list rows.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = available ? AppTheme.greenText : AppTheme.errorColor;
    return Semantics(
      button: onChanged != null,
      toggled: available,
      label: available ? 'Available' : 'Not available',
      child: Material(
        color: color.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(compact ? 10 : 14),
          side: BorderSide(color: color.withValues(alpha: 0.45), width: 1.2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(compact ? 10 : 14),
          onTap: onChanged == null ? null : () => onChanged!(!available),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14, vertical: compact ? 6 : 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(available ? Icons.check_circle_rounded : Icons.remove_circle_outline_rounded, size: compact ? 16 : 20, color: color),
                const SizedBox(width: 6),
                Text(
                  available ? 'Available' : 'Not available',
                  style: TextStyle(fontSize: compact ? 12.5 : 14, fontWeight: FontWeight.w700, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
