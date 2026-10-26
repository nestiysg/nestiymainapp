import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────
// CustomButton
// The app's button: primary (a green gradient with a soft glow),
// secondary (a tinted, outlined button) and text (a quiet pill). All
// three are rounded, press down slightly when tapped and fade when
// disabled.
// ─────────────────────────────────────────────────────────────
enum ButtonVariant { primary, secondary, text }

class CustomButton extends StatefulWidget {
  // ── Required ──────────────────────────────────────────────
  final VoidCallback? onPressed;

  // ── Content ───────────────────────────────────────────────
  final String? label;
  final Widget? child; // fully custom child, overrides label

  // ── Prefix / Suffix ───────────────────────────────────────
  final Widget? prefixIcon; // shown left of label
  final Widget? suffixIcon; // shown right of label
  final double iconSpacing; // gap between icon and label

  // ── Style ─────────────────────────────────────────────────
  final ButtonVariant variant;
  final double? width;
  final double height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  // A solid colour instead of the green gradient (e.g. Apple's black,
  // or red for a destructive action).
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final double borderWidth;
  final TextStyle? textStyle;
  final double? elevation;

  // ── State ─────────────────────────────────────────────────
  final bool isLoading;
  final bool isDisabled;
  final Color? loadingColor;
  final double loadingSize;

  const CustomButton({
    super.key,
    this.onPressed,
    this.label,
    this.child,
    this.prefixIcon,
    this.suffixIcon,
    this.iconSpacing = 8,
    this.variant = ButtonVariant.primary,
    this.width,
    this.height = 56,
    this.padding,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderWidth = 1.2,
    this.textStyle,
    this.elevation,
    this.isLoading = false,
    this.isDisabled = false,
    this.loadingColor,
    this.loadingSize = 20,
  }) : assert(
         label != null || child != null,
         'Provide either a label or a child.',
       );

  /// The primary gradient, light green at the top left to deep green.
  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
  );

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _pressed = false;

  bool get _isInteractive =>
      !widget.isLoading && !widget.isDisabled && widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final radius = w.borderRadius ?? BorderRadius.circular(16);
    final isPrimary = w.variant == ButtonVariant.primary;
    final isSecondary = w.variant == ButtonVariant.secondary;
    final solid = w.backgroundColor;

    final foreground =
        w.foregroundColor ??
        (isPrimary ? Colors.white : AppTheme.greenText);

    // Primary: gradient (or the given colour) with a soft glow under it.
    // Secondary: a light tint of green with a thin border. Text: nothing
    // until pressed.
    final decoration = BoxDecoration(
      borderRadius: radius,
      gradient: isPrimary && solid == null ? CustomButton.gradient : null,
      color: isPrimary
          ? solid
          : isSecondary
          ? (solid ?? AppTheme.primaryColor.withValues(alpha: 0.10))
          : (_pressed ? AppTheme.primaryColor.withValues(alpha: 0.10) : solid),
      border: isSecondary
          ? Border.all(
              color: w.borderColor ?? AppTheme.primaryColor.withValues(alpha: 0.45),
              width: w.borderWidth,
            )
          : null,
      boxShadow: isPrimary && _isInteractive && (w.elevation ?? 1) > 0
          ? [
              BoxShadow(
                color: (solid ?? const Color(0xFF2E7D32)).withValues(alpha: _pressed ? 0.16 : 0.28),
                blurRadius: _pressed ? 10 : 18,
                spreadRadius: -6,
                offset: Offset(0, _pressed ? 4 : 9),
              ),
            ]
          : null,
    );

    final content = w.isLoading
        ? SizedBox(
            height: w.loadingSize,
            width: w.loadingSize,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: w.loadingColor ?? foreground,
            ),
          )
        : w.child ??
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (w.prefixIcon != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(color: foreground, size: 20),
                      child: w.prefixIcon!,
                    ),
                    SizedBox(width: w.iconSpacing),
                  ],
                  Flexible(
                    child: Text(
                      w.label!,
                      overflow: TextOverflow.ellipsis,
                      // Buttons set their own text style, which doesn't
                      // inherit the app font, so name it here.
                      style: (w.textStyle ??
                              const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ))
                          .copyWith(
                            fontFamily: w.textStyle?.fontFamily ?? 'Manrope',
                            color: w.textStyle?.color ?? foreground,
                          ),
                    ),
                  ),
                  if (w.suffixIcon != null) ...[
                    SizedBox(width: w.iconSpacing),
                    IconTheme.merge(
                      data: IconThemeData(color: foreground, size: 20),
                      child: w.suffixIcon!,
                    ),
                  ],
                ],
              );

    return Semantics(
      button: true,
      enabled: _isInteractive,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: _isInteractive || w.isLoading ? 1 : 0.45,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 120),
          scale: _pressed ? 0.97 : 1,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _isInteractive ? (_) => _setPressed(true) : null,
            onTapUp: _isInteractive ? (_) => _setPressed(false) : null,
            onTapCancel: () => _setPressed(false),
            onTap: _isInteractive ? w.onPressed : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: w.width ?? double.infinity,
              height: w.height,
              padding:
                  w.padding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              alignment: Alignment.center,
              decoration: decoration,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// The round "+" button for adding a transaction: the primary gradient
/// with a soft glow.
class AddFab extends StatelessWidget {
  const AddFab({super.key, required this.onPressed, this.tooltip = 'Add'});

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: CustomButton.gradient,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2E7D32).withValues(alpha: 0.35),
                blurRadius: 20,
                spreadRadius: -4,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
            ),
          ),
        ),
      ),
    );
  }
}
