import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../../finance/models/finance_category.dart';

String _money(double amount, String currency) =>
    '$currency ${NumberFormat('#,##0.00').format(amount)}';

/// Tinted highlight row for "Most Expense Group" / "Most Income
/// Group". Shows a muted placeholder when there's no group of that
/// type yet.
class FinanceSummaryTopGroupCard extends StatelessWidget {
  const FinanceSummaryTopGroupCard({
    super.key,
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.iconBg,
    required this.cardBg,
    required this.shareLabel,
    required this.emptyText,
    this.groupName,
    this.amount,
    this.currency,
    this.sharePercent,
    this.categoryIconId,
  });

  final String label;
  final IconData icon;
  final Color accentColor;
  final Color iconBg;
  final Color cardBg;
  final String shareLabel;
  final String emptyText;
  final String? groupName;
  final double? amount;
  final String? currency;
  final double? sharePercent;
  final String? categoryIconId;

  bool get _hasData => groupName != null && amount != null;

  @override
  Widget build(BuildContext context) {
    final category = FinanceCategory.fromId(categoryIconId);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: category != null
                ? SvgPicture.asset(category.assetPath)
                : Icon(icon, color: accentColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: accentColor,
                  ),
                ),
                Text(
                  _hasData ? groupName! : emptyText,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (_hasData) ...[
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _money(amount!, currency ?? 'USD'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
                Text(
                  '${(sharePercent ?? 0).round()}% $shareLabel',
                  style: TextStyle(fontSize: 11, color: AppTheme.greyColor),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
