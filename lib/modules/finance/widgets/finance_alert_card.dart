import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../models/finance_group_summary.dart';

String _money(double amount, String currency) =>
    '$currency ${NumberFormat('#,##0.00').format(amount)}';

// Budget/limit figures show as whole numbers — only actual spend keeps
// decimals.
String _moneyWhole(double amount, String currency) =>
    '$currency ${NumberFormat('#,##0').format(amount)}';

/// "Attention Needed" card — lists groups over their budget/target
/// for the currently-selected period. Hidden entirely when there
/// are none.
class FinanceAlertCard extends StatelessWidget {
  const FinanceAlertCard({super.key, required this.overLimitSummaries});

  final List<FinanceGroupSummary> overLimitSummaries;

  @override
  Widget build(BuildContext context) {
    if (overLimitSummaries.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFEE2E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'ATTENTION NEEDED',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accentColor,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_rounded,
                  size: 20,
                  color: AppTheme.accentColor,
                ),
              ),
            ],
          ),
          Text(
            '${overLimitSummaries.length} Groups out of budget',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          ...overLimitSummaries
              .take(2)
              .map(
                (summary) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _AlertRow(summary: summary),
                ),
              ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'View All Alerts',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.summary});

  final FinanceGroupSummary summary;

  @override
  Widget build(BuildContext context) {
    final currency = summary.group.currency;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFEF2F2)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.accentColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.group.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                Text(
                  'Budget ${_moneyWhole(summary.scaledLimit, currency)}',
                  style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _money(summary.spent, currency),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accentColor,
                ),
              ),
              Text(
                '${_moneyWhole(summary.diff, currency)} over',
                style: TextStyle(fontSize: 10, color: AppTheme.greyColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
