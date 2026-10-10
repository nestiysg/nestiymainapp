import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shared/constants/app_constants.dart';
import '../../theme/app_theme.dart';
import 'custom_button.dart';
import 'custom_textfield.dart';

class CustomAmountAdjustDialog extends StatefulWidget {
  const CustomAmountAdjustDialog({
    super.key,
    required this.title,
    required this.fieldName,
    required this.initialValue,
  });

  final String title;
  final String fieldName;
  final int initialValue;

  static Future<int?> show({
    required BuildContext context,
    required String title,
    required String fieldName,
    required int initialValue,
  }) {
    return showDialog<int>(
      context: context,
      builder: (_) => CustomAmountAdjustDialog(
        title: title,
        fieldName: fieldName,
        initialValue: initialValue,
      ),
    );
  }

  @override
  State<CustomAmountAdjustDialog> createState() =>
      _CustomAmountAdjustDialogState();
}

class _CustomAmountAdjustDialogState extends State<CustomAmountAdjustDialog> {
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.initialValue.toString(),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  int _currentValue() => int.tryParse(_amountController.text.trim()) ?? 0;

  void _changeValue(int delta) {
    final next = (_currentValue() + delta).clamp(0, 999999);
    _amountController.text = next.toString();
    _amountController.selection = TextSelection.fromPosition(
      TextPosition(offset: _amountController.text.length),
    );
  }

  void _save() {
    final parsed = int.tryParse(_amountController.text.trim());
    if (parsed == null || parsed < 0) return;
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Adjust ${widget.fieldName.toLowerCase()} with buttons or type manually.',
              style: TextStyle(fontSize: 13, color: AppTheme.greyColor),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _AmountStepperButton(
                  icon: Icons.remove_rounded,
                  onTap: () => _changeValue(-1),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    controller: _amountController,
                    hint: '0',
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.done,
                    borderColor: AppTheme.dividerColor,
                    focusedBorderColor: AppTheme.primaryColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _AmountStepperButton(
                  icon: Icons.add_rounded,
                  onTap: () => _changeValue(1),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    label: 'Cancel',
                    variant: ButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(),
                    height: 48,
                    borderColor: AppTheme.dividerColor,
                    foregroundColor: AppTheme.greyColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    label: 'Save',
                    onPressed: _save,
                    height: 48,
                    backgroundColor: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountStepperButton extends StatelessWidget {
  const _AmountStepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      child: Ink(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          child: Icon(icon, size: 22, color: AppTheme.primaryColor),
        ),
      ),
    );
  }
}
