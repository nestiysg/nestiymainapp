import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_theme.dart';
import '../../finance/controllers/finance_controller.dart';
import 'finance_summary_custom_range_chip.dart';
import 'finance_summary_overview.dart';
import 'finance_summary_period_nav_strip.dart';
import 'finance_summary_period_selector.dart';
import 'finance_summary_top_group_card.dart';

/// "Finances" dashboard card — period selector, income/expense/
/// cashflow overview with a donut chart, and top expense/income
/// group highlights. Shares [FinanceController] with the Finance
/// tab, so the period and totals always stay in sync.
class FinanceSummarySection extends GetView<FinanceController> {
  const FinanceSummarySection({super.key, required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Finances',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: Text(
                  'See All',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FinanceSummaryPeriodSelector(),
              const FinanceSummaryPeriodNavStrip(),
              const FinanceSummaryCustomRangeChip(),
              const SizedBox(height: 18),
              const FinanceSummaryOverview(),
              const SizedBox(height: 18),
              Obx(() {
                final topExpense = controller.projectedTopExpenseSummary;
                final topIncome = controller.projectedTopIncomeSummary;
                final totalExpense = controller.projectedTotalExpense;
                final totalIncome = controller.projectedTotalIncome;
                final expenseAmount = topExpense == null
                    ? null
                    : controller.projectedSpent(topExpense);
                final incomeAmount = topIncome == null
                    ? null
                    : controller.projectedSpent(topIncome);

                return Column(
                  children: [
                    if (controller.hasActiveProjection)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 13,
                              color: AppTheme.greyTint1,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Includes upcoming recurring transactions',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.greyTint1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    FinanceSummaryTopGroupCard(
                      label: 'MOST EXPENSE GROUP',
                      icon: Icons.receipt_long_outlined,
                      accentColor: AppTheme.accentColor,
                      iconBg: AppTheme.accentColor.withValues(alpha: 0.15),
                      cardBg: AppTheme.accentColor.withValues(alpha: 0.06),
                      shareLabel: 'of spend',
                      emptyText: 'No expenses recorded',
                      groupName: topExpense?.group.name,
                      amount: expenseAmount,
                      currency: topExpense?.group.currency,
                      categoryIconId: topExpense?.group.iconId,
                      sharePercent: (expenseAmount != null && totalExpense > 0)
                          ? (expenseAmount / totalExpense * 100)
                          : null,
                    ),
                    const SizedBox(height: 8),
                    FinanceSummaryTopGroupCard(
                      label: 'MOST INCOME GROUP',
                      icon: Icons.monetization_on_outlined,
                      accentColor: const Color(0xFF5A915F),
                      iconBg: AppTheme.primaryColor.withValues(alpha: 0.18),
                      cardBg: AppTheme.primaryColor.withValues(alpha: 0.09),
                      shareLabel: 'of income',
                      emptyText: 'No income recorded',
                      groupName: topIncome?.group.name,
                      amount: incomeAmount,
                      currency: topIncome?.group.currency,
                      categoryIconId: topIncome?.group.iconId,
                      sharePercent: (incomeAmount != null && totalIncome > 0)
                          ? (incomeAmount / totalIncome * 100)
                          : null,
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
