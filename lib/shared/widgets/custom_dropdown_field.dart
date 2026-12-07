import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────
// CustomDropdownField<T>
// A fully customizable generic dropdown field that mirrors the
// look and API of CustomTextField — same borders, header, hint,
// validation, error display, and loading state.
// ─────────────────────────────────────────────────────────────

class CustomDropdownField<T> extends StatelessWidget {
  // ── Label / Hint ──────────────────────────────────────────
  final String? headerText;
  final String? hint;

  // ── Value & Items ─────────────────────────────────────────
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  // ── Validation ────────────────────────────────────────────
  final String? Function(T?)? validator;
  final AutovalidateMode autovalidateMode;

  // ── External error (non-Form validation) ──────────────────
  final String? errorText;

  // ── State ─────────────────────────────────────────────────
  final bool isLoading;
  final bool enabled;

  // ── Style (mirrors CustomTextField) ───────────────────────
  final Color? fillColor;
  final BorderRadius? borderRadius;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double borderWidth;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? hintStyle;
  final TextStyle? itemStyle;

  const CustomDropdownField({
    super.key,
    this.headerText,
    this.hint,
    this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.errorText,
    this.isLoading = false,
    this.enabled = true,
    this.fillColor,
    this.borderRadius,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderWidth = 1.0,
    this.contentPadding,
    this.hintStyle,
    this.itemStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = borderRadius ?? BorderRadius.circular(8);
    final effectivePadding =
        contentPadding ??
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14);

    final hasExternalError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Optional header label ──────────────────────────────
        if (headerText != null) ...[
          Text(
            headerText!,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
        ],

        // ── Field (spinner while loading) ──────────────────────
        if (isLoading)
          Container(
            height: 52,
            decoration: BoxDecoration(
              color: fillColor ?? AppTheme.glassField,
              borderRadius: radius,
              border: Border.all(
                color: borderColor ?? AppTheme.dividerColor,
                width: borderWidth,
              ),
            ),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          )
        else
          DropdownButtonFormField<T>(
            initialValue: value,
            autovalidateMode: autovalidateMode,
            validator: validator,
            isExpanded: true,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppTheme.greyColor,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: fillColor ?? AppTheme.glassField,
              contentPadding: effectivePadding,
              hintText: hint,
              hintStyle: hintStyle ?? TextStyle(color: AppTheme.greyTint1),
              // Borders
              border: OutlineInputBorder(borderRadius: radius),
              enabledBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(
                  color: hasExternalError
                      ? (errorBorderColor ?? theme.colorScheme.error)
                      : (borderColor ?? AppTheme.dividerColor),
                  width: borderWidth,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(
                  color: focusedBorderColor ?? theme.colorScheme.primary,
                  width: borderWidth + 1,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(
                  color: errorBorderColor ?? theme.colorScheme.error,
                  width: borderWidth,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(
                  color: errorBorderColor ?? theme.colorScheme.error,
                  width: borderWidth + 1,
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(
                  color: AppTheme.dividerColor,
                  width: borderWidth,
                ),
              ),
            ),
            items: items,
            onChanged: enabled ? onChanged : null,
          ),

        // ── External error text ────────────────────────────────
        if (hasExternalError) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              errorText!,
              style: TextStyle(
                fontSize: 12,
                color: errorBorderColor ?? theme.colorScheme.error,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
