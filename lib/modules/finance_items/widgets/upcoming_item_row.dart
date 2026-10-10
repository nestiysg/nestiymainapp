import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../../finance/models/finance_group_model.dart';
import '../controllers/finance_items_controller.dart';
import '../models/upcoming_occurrence.dart';

String _money(double amount, String currency) =>
    '$currency ${NumberFormat('#,##0.00').format(amount)}';

const _scheduleLabels = {
  BudgetResetFrequency.daily: 'Daily',
  BudgetResetFrequency.weekly: 'Weekly',
  BudgetResetFrequency.monthly: 'Monthly',
  BudgetResetFrequency.yearly: 'Yearly',
};

/// A not-yet-occurred recurring transaction, rendered inline in the
/// same "item details" list as real transactions (FinanceItemRow) —
/// same layout/typography/recurring pill, just no Edit tap target,
/// since there's no real financeItems doc behind it yet.
class UpcomingItemRow extends GetView<FinanceItemsController> {
  const UpcomingItemRow({super.key, required this.occurrence});

  final UpcomingOccurrence occurrence;

  static final _dateFormat = DateFormat('d MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final isExpense =
        controller.group.value?.type == FinanceGroupType.expenses;
    final amountColor = isExpense
        ? AppTheme.accentColor
        : const Color(0xFF15803D);
    final amountText =
        '${isExpense ? '-' : '+'} ${_money(occurrence.amount, occurrence.currency)}';
    final title = (occurrence.note ?? '').trim().isNotEmpty
        ? occurrence.note!.trim()
        : 'Recurring';
    final scheduleLabel = _scheduleLabels[occurrence.frequency] ?? '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color: AppTheme.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _UpcomingThumbnail(),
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
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      amountText,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: amountColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Text(
                      _dateFormat.format(occurrence.date),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.greyColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.autorenew_rounded,
                            size: 10,
                            color: Color(0xFF5A915F),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            scheduleLabel,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF5A915F),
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

/// Matches FinanceItemRow's _Thumbnail size/shape, but there's no bill
/// photo for a projected occurrence — always the placeholder icon.
class _UpcomingThumbnail extends StatelessWidget {
  const _UpcomingThumbnail();

  static const double _size = 52;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: _size,
        height: _size,
        color: AppTheme.backgroundColor,
        child: Center(
          child: Icon(
            Icons.event_repeat_outlined,
            color: AppTheme.greyTint1,
            size: 22,
          ),
        ),
      ),
    );
  }
}
