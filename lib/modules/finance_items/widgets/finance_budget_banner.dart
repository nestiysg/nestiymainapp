import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../finance/models/finance_group_model.dart';
import '../../finance/models/finance_period.dart';
import '../controllers/finance_items_controller.dart';
import '../../../theme/app_theme.dart';

String _money(double amount, String currency) =>
    '$currency ${NumberFormat('#,##0.00').format(amount)}';

// Budget/limit figures show as whole numbers — only actual spend keeps
// decimals.
String _moneyWhole(double amount, String currency) =>
    '$currency ${NumberFormat('#,##0').format(amount)}';

/// Summary card showing spend for the period selected on the main
/// Finance page against the group's limit, with an over-budget
/// warning style when exceeded.
class FinanceBudgetBanner extends GetView<FinanceItemsController> {
  const FinanceBudgetBanner({super.key});

  static Color get _overBg => AppTheme.warningSurface;
  static Color get _overBorder => AppTheme.warningBorderStrong;
  static Color get _overAccent => AppTheme.warningAccentStrong;
  static Color get _overTitle => AppTheme.warningTitle;
  static Color get _overSubtitle => AppTheme.warningText;

  static Color get _okBg => AppTheme.successSurface;
  static Color get _okBorder => AppTheme.successBorder;
  static Color get _okAccent => AppTheme.incomeColor;
  static Color get _okTitle => AppTheme.successTitle;
  static Color get _okSubtitle => AppTheme.successText;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final group = controller.group.value;
      if (group == null) return const SizedBox.shrink();

      // "Within Budget" / "Over Budget" only makes sense against an
      // expense limit — income groups have no such notion.
      if (group.type == FinanceGroupType.income) {
        return const SizedBox.shrink();
      }

      // While the summary is loading, `group` can already be set (fetched
      // first) while `periodSpent`/`periodCount` are still their default
      // zero values — rendering the real card in that window flashes a
      // false "Within Budget" state. Show a shimmer for the whole loading
      // window instead.
      if (controller.isLoadingSummary.value) {
        return const _FinanceBudgetBannerShimmer();
      }

      // Fold in this group's upcoming total — real future-dated items
      // plus projected recurring occurrences for the rest of whichever
      // period is selected (see FinanceItemsController.upcomingTotal)
      // — so the banner warns about a budget that's headed over, not
      // just one that's already over.
      final actualSpent = controller.periodSpent.value;
      final upcomingTotal = controller.upcomingTotal;
      final spent = actualSpent + upcomingTotal;
      final count = controller.periodCount.value;
      final limit = controller.scaledLimit(group);
      final hasLimit = limit > 0;
      final over = hasLimit && spent > limit;
      final currency = group.currency;
      final expenseWord = count == 1 ? 'expense' : 'expenses';
      final periodLabel = controller.selectedPeriod.label;
      final subtitle =
          '$count $expenseWord $periodLabel${upcomingTotal > 0 ? ' + upcoming' : ''}';

      final bg = over ? _overBg : _okBg;
      final border = over ? _overBorder : _okBorder;
      final accent = over ? _overAccent : _okAccent;
      final titleColor = over ? _overTitle : _okTitle;
      final subtitleColor = over ? _overSubtitle : _okSubtitle;

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    over
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_outline_rounded,
                    color: accent,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          over ? 'Over Budget' : 'Within Budget',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _money(spent, currency),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                      if (hasLimit)
                        Text(
                          'of ${_moneyWhole(limit, currency)}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: subtitleColor,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (hasLimit) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (spent / limit).clamp(0, 1).toDouble(),
                    minHeight: 6,
                    backgroundColor: border,
                    valueColor: AlwaysStoppedAnimation(accent),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}

class _FinanceBudgetBannerShimmer extends StatelessWidget {
  const _FinanceBudgetBannerShimmer();

  static Color get _bg => AppTheme.greyTint2;
  static Color get _border => AppTheme.dividerColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const _ShimmerBox(width: 22, height: 22, radius: 11),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _ShimmerBox(width: 100, height: 15, radius: 4),
                      SizedBox(height: 6),
                      _ShimmerBox(width: 130, height: 12, radius: 4),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: const [
                    _ShimmerBox(width: 70, height: 16, radius: 4),
                    SizedBox(height: 6),
                    _ShimmerBox(width: 50, height: 11, radius: 4),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            const _ShimmerBox(width: double.infinity, height: 6, radius: 999),
          ],
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatefulWidget {
  const _ShimmerBox({
    required this.width,
    required this.height,
    this.radius = 8,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final start = -1.0 + (_controller.value * 2.0);
        final end = start + 1.0;

        return ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(start, 0),
            end: Alignment(end, 0),
            colors: [
              AppTheme.dividerColor,
              AppTheme.greyTint2,
              AppTheme.dividerColor,
            ],
            stops: const [0.1, 0.45, 0.9],
          ).createShader(bounds),
          blendMode: BlendMode.srcATop,
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: AppTheme.dividerColor,
              borderRadius: BorderRadius.circular(widget.radius),
            ),
          ),
        );
      },
    );
  }
}
