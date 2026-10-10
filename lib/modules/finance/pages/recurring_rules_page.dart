import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/custom_app_bar.dart';
import '../../../theme/app_theme.dart';
import '../../finance_items/models/finance_recurring_rule_model.dart';
import '../controllers/finance_controller.dart';
import '../models/finance_group_model.dart';
import '../widgets/edit_recurring_rule_sheet.dart';

String _money(double amount, String currency) =>
    '$currency ${NumberFormat('#,##0.00').format(amount)}';

const _scheduleLabels = {
  BudgetResetFrequency.daily: 'Daily',
  BudgetResetFrequency.weekly: 'Weekly',
  BudgetResetFrequency.monthly: 'Monthly',
  BudgetResetFrequency.yearly: 'Yearly',
};

/// Lists every currently-active recurring rule for the group this page
/// was opened from (see finance_items_list_page.dart's secondary app
/// bar icon) — swipe to stop one. This deactivates the rule rather
/// than deleting its doc (matching the other "stop recurring" paths
/// elsewhere); every transaction it already generated (past or
/// upcoming) stays exactly as it is regardless.
class RecurringRulesPage extends GetView<FinanceController> {
  const RecurringRulesPage({super.key});

  static final _dateFormat = DateFormat('d MMM yyyy');

  String? get _groupId {
    final args = Get.arguments;
    return args is Map ? args['groupId'] as String? : null;
  }

  String? get _groupName {
    final args = Get.arguments;
    return args is Map ? args['groupName'] as String? : null;
  }

  Future<bool> _confirmStop(
    BuildContext context,
    FinanceRecurringRuleModel rule,
  ) async {
    final title = (rule.note ?? '').trim().isNotEmpty
        ? rule.note!.trim()
        : rule.groupName;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        title: const Text('Stop Recurring'),
        content: Text(
          'Stop "$title" from recurring? Transactions it already '
          'created past or upcoming are not affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Stop'),
          ),
        ],
      ),
    );

    if (result == true) {
      await controller.deactivateRecurringRule(rule);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: CustomAppBar(
          leadingIcon: Icons.arrow_back,
          title: _groupName != null
              ? '$_groupName · Recurring'
              : 'Recurring Rules',
          leadingOnTap: () => Get.back(),
        ),
      ),
      body: Obx(() {
        final groupId = _groupId;
        final rules = groupId == null
            ? controller.recurringRules
            : controller.recurringRules
                  .where((r) => r.groupId == groupId)
                  .toList();

        if (rules.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_repeat_outlined,
                    size: 48,
                    color: AppTheme.greyTint1,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No recurring rules',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Turn "Recurring" on when adding or editing a '
                    'transaction to see it here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppTheme.greyColor),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: rules.length,
          separatorBuilder: (context, index) =>
              const Divider(height: 1, color: AppTheme.dividerColor),
          itemBuilder: (context, index) {
            final rule = rules[index];
            return Dismissible(
              key: Key(rule.id),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) => _confirmStop(context, rule),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                color: Colors.red,
                child: const Icon(Icons.delete, color: Colors.white, size: 28),
              ),
              child: _RecurringRuleRow(rule: rule, dateFormat: _dateFormat),
            );
          },
        );
      }),
    );
  }
}

class _RecurringRuleRow extends StatelessWidget {
  const _RecurringRuleRow({required this.rule, required this.dateFormat});

  final FinanceRecurringRuleModel rule;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final isExpense = rule.type == FinanceGroupType.expenses;
    final amountColor = isExpense
        ? AppTheme.accentColor
        : const Color(0xFF15803D);
    final title = (rule.note ?? '').trim().isNotEmpty
        ? rule.note!.trim()
        : rule.groupName;
    final scheduleLabel = _scheduleLabels[rule.frequency] ?? '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color: AppTheme.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.autorenew_rounded,
              color: AppTheme.primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${isExpense ? '-' : '+'} ${_money(rule.amount, rule.currency)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: amountColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  rule.groupName,
                  style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        scheduleLabel,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF5A915F),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Next: ${dateFormat.format(rule.nextRunDate)}',
                      style: TextStyle(fontSize: 11, color: AppTheme.greyColor),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => EditRecurringRuleSheet.show(context, rule),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 12,
                            color: AppTheme.greyTint1,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Edit',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.greyTint1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
