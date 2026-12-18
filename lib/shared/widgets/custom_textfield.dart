import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────
// CustomTextField
// A fully customizable text field with nullable prefix/suffix,
// password toggle, validation, and rich styling options.
// ─────────────────────────────────────────────────────────────

class CustomTextField extends StatefulWidget {
  // ── Label / Hint ──────────────────────────────────────────
  final String? label;
  final String? hint;
  final String? helperText;
  final String? counterText;
  final String? headerText;

  // ── Controller & Focus ────────────────────────────────────
  final TextEditingController? controller;
  final FocusNode? focusNode;

  // ── Validation ────────────────────────────────────────────
  final String? Function(String?)? validator;
  final AutovalidateMode autovalidateMode;

  // ── Input config ──────────────────────────────────────────
  final TextInputType keyboardType;
  final TextAlign textAlign;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final bool readOnly;
  final bool enabled;
  final bool autofocus;
  final String? initialValue;

  // ── Prefix / Suffix ───────────────────────────────────────
  final Widget? prefixIcon; // icon inside the border (left)
  final Widget?
  suffixIcon; // icon inside the border (right); hidden when obscureText=true
  final Widget? prefix; // widget before the field text (outside border)
  final Widget? suffix; // widget after the field text (outside border)
  final String? prefixText;
  final String? suffixText;
  final TextStyle? prefixStyle;
  final TextStyle? suffixStyle;

  // ── Style ─────────────────────────────────────────────────
  final TextStyle? textStyle;
  final TextStyle? labelStyle;
  final TextStyle? hintStyle;
  final TextStyle? helperStyle;
  final TextStyle? errorStyle;
  final Color? fillColor;
  final bool filled;
  final BorderRadius? borderRadius;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double borderWidth;
  final EdgeInsetsGeometry? contentPadding;

  // ── Callbacks ─────────────────────────────────────────────
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldSetter<String>? onSaved;

  const CustomTextField({
    super.key,
    this.label,
    this.hint,
    this.helperText,
    this.counterText,
    this.controller,
    this.focusNode,
    this.validator,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.keyboardType = TextInputType.text,
    this.textAlign = TextAlign.start,
    this.textInputAction,
    this.inputFormatters,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.readOnly = false,
    this.enabled = true,
    this.autofocus = false,
    this.initialValue,
    this.prefixIcon,
    this.suffixIcon,
    this.prefix,
    this.suffix,
    this.prefixText,
    this.suffixText,
    this.prefixStyle,
    this.suffixStyle,
    this.textStyle,
    this.labelStyle,
    this.hintStyle,
    this.helperStyle,
    this.errorStyle,
    this.fillColor,
    this.filled = true,
    this.borderRadius,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderWidth = 1.0,
    this.contentPadding,
    this.onChanged,
    this.onTap,
    this.onFieldSubmitted,
    this.onSaved,
    this.headerText,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  void _toggleObscure() => setState(() => _obscureText = !_obscureText);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = widget.borderRadius ?? BorderRadius.circular(8);

    // Build suffix: password toggle takes priority; fallback to widget.suffixIcon
    final Widget? resolvedSuffix = widget.obscureText
        ? IconButton(
            icon: Icon(
              _obscureText
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppTheme.greyColor,
            ),
            onPressed: _toggleObscure,
          )
        : widget.suffixIcon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.headerText != null) ...[
          Text(
            widget.headerText ?? '',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          initialValue: widget.controller == null ? widget.initialValue : null,
          validator: widget.validator,
          autovalidateMode: widget.autovalidateMode,
          keyboardType: widget.keyboardType,
          textAlign: widget.textAlign,
          textInputAction: widget.textInputAction,
          inputFormatters: widget.inputFormatters,
          obscureText: _obscureText,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          readOnly: widget.readOnly,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          style: widget.textStyle,
          onChanged: widget.onChanged,
          onTap: widget.onTap,
          onFieldSubmitted: widget.onFieldSubmitted,
          onSaved: widget.onSaved,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            helperText: widget.helperText,
            counterText: widget.counterText,

            // Prefix / Suffix widgets
            prefixIcon: widget.prefixIcon,
            suffixIcon: resolvedSuffix,
            prefix: widget.prefix,
            suffix: widget.suffix,
            prefixText: widget.prefixText,
            suffixText: widget.suffixText,
            prefixStyle: widget.prefixStyle,
            suffixStyle: widget.suffixStyle,

            // Text styles
            labelStyle:
                widget.labelStyle ??
                TextStyle(
                  color: AppTheme.greyColor,
                  fontWeight: FontWeight.w500,
                ),
            hintStyle:
                widget.hintStyle ?? TextStyle(color: AppTheme.greyTint1),
            helperStyle: widget.helperStyle,
            errorStyle: widget.errorStyle,

            // Fill
            filled: widget.filled,
            fillColor: widget.fillColor ?? AppTheme.glassField,

            // Content padding
            contentPadding:
                widget.contentPadding ??
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),

            // Borders
            border: OutlineInputBorder(borderRadius: radius),
            enabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: widget.borderColor ?? AppTheme.dividerColor,
                width: widget.borderWidth,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: widget.focusedBorderColor ?? theme.colorScheme.primary,
                width: widget.borderWidth + 1,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: widget.errorBorderColor ?? theme.colorScheme.error,
                width: widget.borderWidth,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: widget.errorBorderColor ?? theme.colorScheme.error,
                width: widget.borderWidth + 1,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: AppTheme.dividerColor,
                width: widget.borderWidth,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
