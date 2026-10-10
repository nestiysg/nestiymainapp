import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_textfield.dart';
import '../../../theme/app_theme.dart';
import '../../finance_items/models/finance_recurring_rule_model.dart';
import '../controllers/finance_controller.dart';
import '../models/finance_group_model.dart';

/// Bottom sheet for editing a recurring rule's amount/note/frequency
/// (Recurring Rules page "Edit"). Group/type/currency are
/// intentionally not editable here — see
/// FinanceController.updateRecurringRule for why.
class EditRecurringRuleSheet extends StatefulWidget {
  const EditRecurringRuleSheet({super.key, required this.rule});

  final FinanceRecurringRuleModel rule;

  static Future<void> show(
    BuildContext context,
    FinanceRecurringRuleModel rule,
  ) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditRecurringRuleSheet(rule: rule),
    );
  }

  @override
  State<EditRecurringRuleSheet> createState() => _EditRecurringRuleSheetState();
}

class _EditRecurringRuleSheetState extends State<EditRecurringRuleSheet> {
  static const _labels = {
    BudgetResetFrequency.daily: 'Daily',
    BudgetResetFrequency.weekly: 'Weekly',
    BudgetResetFrequency.monthly: 'Monthly',
    BudgetResetFrequency.yearly: 'Yearly',
  };

  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late BudgetResetFrequency _frequency;
  bool _isSaving = false;
  String? _amountError;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.rule.amount.toStringAsFixed(2),
    );
    _noteController = TextEditingController(text: widget.rule.note ?? '');
    _frequency = widget.rule.frequency;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _amountError = 'Enter a valid amount');
      return;
    }

    setState(() {
      _isSaving = true;
      _amountError = null;
    });

    final note = _noteController.text.trim();
    await Get.find<FinanceController>().updateRecurringRule(
      widget.rule,
      amount: amount,
      note: note.isEmpty ? null : note,
      frequency: _frequency,
    );

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Edit Recurring Transaction',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              headerText: 'Amount',
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              prefixText: '${widget.rule.currency} ',
            ),
            if (_amountError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  _amountError!,
                  style: TextStyle(fontSize: 12, color: AppTheme.accentColor),
                ),
              ),
            const SizedBox(height: 14),
            CustomTextField(
              headerText: 'Note (optional)',
              controller: _noteController,
            ),
            const SizedBox(height: 14),
            Text(
              'Frequency',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: Row(
                children: _labels.entries.map((entry) {
                  final selected = entry.key == _frequency;
                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(9),
                      onTap: () => setState(() => _frequency = entry.key),
                      child: Container(
                        height: 34,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppTheme.primaryColor.withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          entry.value,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? const Color(0xFF5A915F)
                                : AppTheme.greyColor,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 22),
            CustomButton(
              label: 'Save Changes',
              height: 50,
              isLoading: _isSaving,
              onPressed: _isSaving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
