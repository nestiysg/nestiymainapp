import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────
// CustomButton
// A fully customizable button that covers primary, secondary,
// text, and icon-only use-cases through the [variant] parameter.
// ─────────────────────────────────────────────────────────────
enum ButtonVariant { primary, secondary, text }

class CustomButton extends StatelessWidget {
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
    this.borderWidth = 1.5,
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

  bool get _isInteractive => !isLoading && !isDisabled && onPressed != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = borderRadius ?? BorderRadius.circular(8);
    final effectivePadding =
        padding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 12);

    Widget buttonContent = isLoading
        ? SizedBox(
            height: loadingSize,
            width: loadingSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color:
                  loadingColor ??
                  (variant == ButtonVariant.primary
                      ? Colors.white
                      : theme.colorScheme.primary),
            ),
          )
        : child ??
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (prefixIcon != null) ...[
                    prefixIcon!,
                    SizedBox(width: iconSpacing),
                  ],
                  Text(
                    label!,
                    // Buttons set their own text style, which doesn't inherit
                    // the app font, so name it here.
                    style:
                        (textStyle ??
                                const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ))
                            .copyWith(fontFamily: textStyle?.fontFamily ?? 'Manrope'),
                  ),
                  if (suffixIcon != null) ...[
                    SizedBox(width: iconSpacing),
                    suffixIcon!,
                  ],
                ],
              );

    final sizedContent = SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: _buildButton(
        context: context,
        radius: radius,
        padding: effectivePadding,
        child: buttonContent,
      ),
    );

    return sizedContent;
  }

  Widget _buildButton({
    required BuildContext context,
    required BorderRadius radius,
    required EdgeInsetsGeometry padding,
    required Widget child,
  }) {
    final theme = Theme.of(context);

    switch (variant) {
      case ButtonVariant.secondary:
        return OutlinedButton(
          onPressed: _isInteractive ? onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: foregroundColor ?? theme.colorScheme.primary,
            backgroundColor: backgroundColor,
            padding: padding,
            elevation: elevation ?? 0,
            shape: RoundedRectangleBorder(borderRadius: radius),
            side: BorderSide(
              color: borderColor ?? theme.colorScheme.primary,
              width: borderWidth,
            ),
          ),
          child: child,
        );

      case ButtonVariant.text:
        return TextButton(
          onPressed: _isInteractive ? onPressed : null,
          style: TextButton.styleFrom(
            foregroundColor: foregroundColor ?? theme.colorScheme.primary,
            backgroundColor: backgroundColor,
            padding: padding,
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          child: child,
        );

      case ButtonVariant.primary:
        return ElevatedButton(
          onPressed: _isInteractive ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? theme.colorScheme.primary,
            foregroundColor: foregroundColor ?? Colors.white,
            padding: padding,
            elevation: elevation ?? 0,
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          child: child,
        );
    }
  }
}
