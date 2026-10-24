import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────
// CustomSearchableDropdownField<T>
// A tappable field that opens a bottom-sheet with an inline
// search box. Mirrors the look and API of CustomDropdownField.
// ─────────────────────────────────────────────────────────────

class CustomSearchableDropdownField<T> extends StatelessWidget {
  // ── Header / Hint ──────────────────────────────────────────
  final String? headerText;
  final String? hint;
  final String? searchHint;
  final String? sheetTitle;

  // ── Value & Items ─────────────────────────────────────────
  final T? value;
  final List<T> items;

  /// Converts an item to the string shown in the field and list.
  final String Function(T) displayStringForOption;
  final ValueChanged<T?>? onChanged;

  // ── External error (non-Form validation) ──────────────────
  final String? errorText;

  // ── State ─────────────────────────────────────────────────
  final bool isLoading;
  final bool enabled;

  // ── Style (mirrors CustomTextField / CustomDropdownField) ──
  final Color? fillColor;
  final BorderRadius? borderRadius;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double borderWidth;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? hintStyle;
  final TextStyle? valueStyle;

  const CustomSearchableDropdownField({
    super.key,
    this.headerText,
    this.hint,
    this.searchHint,
    this.sheetTitle,
    this.value,
    required this.items,
    required this.displayStringForOption,
    this.onChanged,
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
    this.valueStyle,
  });

  void _openSheet(BuildContext context) {
    if (!enabled || isLoading) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SearchSheet<T>(
        items: items,
        selectedValue: value,
        displayStringForOption: displayStringForOption,
        searchHint: searchHint ?? 'Search...',
        title: sheetTitle ?? headerText ?? 'Select',
        onSelected: (item) => onChanged?.call(item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = borderRadius ?? BorderRadius.circular(8);
    final hasError = errorText != null && errorText!.isNotEmpty;
    final displayText = value != null
        ? displayStringForOption(value as T)
        : null;

    final effectiveBorderColor = hasError
        ? (errorBorderColor ?? theme.colorScheme.error)
        : (borderColor ?? AppTheme.dividerColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Optional header label ────────────────────────────
        if (headerText != null) ...[
          Text(
            headerText!,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
        ],

        // ── Field ────────────────────────────────────────────
        if (isLoading)
          _LoadingField(
            radius: radius,
            fillColor: fillColor,
            borderColor: borderColor ?? AppTheme.dividerColor,
            borderWidth: borderWidth,
          )
        else
          GestureDetector(
            onTap: () => _openSheet(context),
            behavior: HitTestBehavior.opaque,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding:
                  contentPadding ??
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: enabled
                    ? (fillColor ?? AppTheme.white)
                    : AppTheme.greyTint2,
                borderRadius: radius,
                border: Border.all(
                  color: enabled ? effectiveBorderColor : AppTheme.dividerColor,
                  width: borderWidth,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      displayText ?? hint ?? '',
                      style: displayText != null
                          ? (valueStyle ?? const TextStyle(fontSize: 15))
                          : (hintStyle ??
                                TextStyle(
                                  color: AppTheme.greyTint1,
                                  fontSize: 15,
                                )),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppTheme.greyColor,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),

        // ── External error text ──────────────────────────────
        if (hasError) ...[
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

// ─────────────────────────────────────────────────────────────
// Loading placeholder
// ─────────────────────────────────────────────────────────────
class _LoadingField extends StatelessWidget {
  const _LoadingField({
    required this.radius,
    required this.fillColor,
    required this.borderColor,
    required this.borderWidth,
  });

  final BorderRadius radius;
  final Color? fillColor;
  final Color borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: fillColor ?? AppTheme.white,
        borderRadius: radius,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Bottom sheet with search + filtered list
// ─────────────────────────────────────────────────────────────
class _SearchSheet<T> extends StatefulWidget {
  const _SearchSheet({
    required this.items,
    required this.selectedValue,
    required this.displayStringForOption,
    required this.searchHint,
    required this.title,
    required this.onSelected,
  });

  final List<T> items;
  final T? selectedValue;
  final String Function(T) displayStringForOption;
  final String searchHint;
  final String title;
  final ValueChanged<T> onSelected;

  @override
  State<_SearchSheet<T>> createState() => _SearchSheetState<T>();
}

class _SearchSheetState<T> extends State<_SearchSheet<T>> {
  late List<T> _filtered;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
    _searchController.addListener(_filter);
  }

  void _filter() {
    final q = _searchController.text.trim().toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? widget.items
          : widget.items
                .where(
                  (i) => widget
                      .displayStringForOption(i)
                      .toLowerCase()
                      .contains(q),
                )
                .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: screenHeight * 0.72,
        minHeight: screenHeight * 0.4,
      ),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag handle ────────────────────────────────────
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // ── Title + close ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.close_rounded,
                    color: AppTheme.greyTint1,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Search field ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: widget.searchHint,
                hintStyle: TextStyle(color: AppTheme.greyTint1, fontSize: 14),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppTheme.greyTint1,
                  size: 20,
                ),
                filled: true,
                fillColor: AppTheme.greyTint2,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: theme.colorScheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: AppTheme.dividerColor),

          // ── Results ────────────────────────────────────────
          Flexible(
            child: _filtered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 44,
                          color: AppTheme.greyTint1,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No results found',
                          style: TextStyle(
                            color: AppTheme.greyTint1,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, color: AppTheme.greyTint2),
                    itemBuilder: (context, index) {
                      final item = _filtered[index];
                      final label = widget.displayStringForOption(item);
                      final isSelected = item == widget.selectedValue;
                      return ListTile(
                        title: Text(
                          label,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : null,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_rounded,
                                color: theme.colorScheme.primary,
                                size: 20,
                              )
                            : null,
                        onTap: () {
                          widget.onSelected(item);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
