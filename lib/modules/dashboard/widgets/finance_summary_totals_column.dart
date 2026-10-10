import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';

String _money(double amount, String currency) =>
    '$currency ${NumberFormat('#,##0.00').format(amount)}';

/// Income / Expenses / divider / Total Cashflow text column.
class FinanceSummaryTotalsColumn extends StatelessWidget {
  const FinanceSummaryTotalsColumn({
    super.key,
    required this.currency,
    required this.income,
    required this.expense,
    required this.cashflow,
  });

  final String currency;
  final double income;
  final double expense;
  final double cashflow;

  @override
  Widget build(BuildContext context) {
    final over = cashflow < 0;
    final cashflowColor = over ? AppTheme.accentColor : const Color(0xFF5A915F);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StatBlock(
          dotColor: AppTheme.primaryColor,
          label: 'Income',
          value: _money(income, currency),
        ),
        const SizedBox(height: 14),
        _StatBlock(
          dotColor: AppTheme.accentColor,
          label: 'Expenses',
          value: _money(expense, currency),
        ),
        const SizedBox(height: 14),
        Container(height: 1, color: AppTheme.dividerColor),
        const SizedBox(height: 14),
        Text(
          'TOTAL CASHFLOW',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: AppTheme.greyColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${over ? '-' : '+'} ${_money(cashflow.abs(), currency)}',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: cashflowColor,
          ),
        ),
      ],
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.dotColor,
    required this.label,
    required this.value,
  });

  final Color dotColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
                color: AppTheme.greyColor,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
