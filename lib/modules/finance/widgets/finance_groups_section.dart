import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../routes/app_routes.dart';
import '../../../theme/app_theme.dart';
import '../controllers/finance_controller.dart';
import '../models/finance_category.dart';
import '../models/finance_group_model.dart';
import '../models/finance_group_summary.dart';

String _money(double amount, String currency) =>
    '$currency ${NumberFormat('#,##0.00').format(amount)}';

// Budget/limit figures show as whole numbers — only actual spend keeps
// decimals.
String _moneyWhole(double amount, String currency) =>
    '$currency ${NumberFormat('#,##0').format(amount)}';

/// "Groups" section — a card per finance group with a spend-vs-limit
/// badge and progress bar for the currently-selected period. Cards can
/// be long-pressed and dragged to reorder them.
class FinanceGroupsSection extends StatelessWidget {
  const FinanceGroupsSection({
    super.key,
    required this.summaries,
    required this.onDeleteGroup,
    required this.onReorder,
  });

  final List<FinanceGroupSummary> summaries;
  final Future<void> Function(FinanceGroupModel group) onDeleteGroup;
  final void Function(int oldIndex, int newIndex) onReorder;

  Future<bool> _confirmDeleteGroup(
    BuildContext context,
    FinanceGroupModel group,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        title: const Text('Delete Group'),
        content: Text(
          'Are you sure you want to delete "${group.name}"? All transactions in this group will also be permanently deleted. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (result == true) {
      await onDeleteGroup(group);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Groups',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                ),
              ),
              if (summaries.length > 1)
                Text(
                  'Hold & drag to reorder',
                  style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
                ),
            ],
          ),
        ),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: summaries.length,
          // onReorderItem replaces this only from Flutter 3.41; keep
          // onReorder so older SDKs allowed by pubspec still build.
          // ignore: deprecated_member_use
          onReorder: onReorder,
          // Lift the dragged card with a slight scale instead of the
          // default rectangular elevation, which would also shade the
          // card's bottom margin.
          proxyDecorator: (child, index, animation) => AnimatedBuilder(
            animation: animation,
            builder: (context, child) => Transform.scale(
              scale: 1 + 0.03 * Curves.easeOut.transform(animation.value),
              child: child,
            ),
            child: Material(type: MaterialType.transparency, child: child),
          ),
          itemBuilder: (context, index) {
            final summary = summaries[index];
            return Dismissible(
              key: ValueKey(summary.group.id),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) =>
                  _confirmDeleteGroup(context, summary.group),
              background: Container(
                margin: const EdgeInsets.only(bottom: 12),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.delete,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              child: _GroupCard(summary: summary),
            );
          },
        ),
      ],
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.summary});

  final FinanceGroupSummary summary;

  @override
  Widget build(BuildContext context) {
    final currency = summary.group.currency;
    final isIncome = summary.group.type == FinanceGroupType.income;
    // Folds in upcoming recurring + future-dated amounts for the rest
    // of the period, not just what's already posted — matches the
    // per-group "Within Budget" banner (finance_budget_banner.dart),
    // which already includes this. Used for both types now: income's
    // "Total" and, below, the expense "Remaining"/"Over budget" badge
    // and every card's progress bar.
    final projectedSpent = Get.find<FinanceController>().projectedSpent(
      summary,
    );
    // Going over a budget is bad (expenses), but going over an income
    // target is good — only flag expenses as "over" for color/label.
    final over =
        summary.hasLimit &&
        projectedSpent > summary.scaledLimit &&
        !isIncome;
    final category = FinanceCategory.fromId(summary.group.iconId);
    final badgeColor = over ? AppTheme.accentColor : const Color(0xFF5A915F);
    final badgeBg = over
        ? AppTheme.accentColor.withValues(alpha: 0.1)
        : AppTheme.primaryColor.withValues(alpha: 0.12);
    // Income groups always show a total, never "Remaining" / "Over
    // budget" — those only make sense against an expense budget.
    final projectedDiff = (projectedSpent - summary.scaledLimit).abs();
    final badgeLabel = isIncome
        ? '${_money(projectedSpent, currency)} Total'
        : summary.hasLimit
        ? '${_moneyWhole(projectedDiff, currency)} ${over ? 'Over budget' : 'Remaining'}'
        : _money(projectedSpent, currency);
    final progress = summary.hasLimit
        ? (projectedSpent / summary.scaledLimit).clamp(0, 1).toDouble()
        : 1.0;

    return GestureDetector(
      onTap: () => Get.toNamed(
        Routes.financeItems(summary.group.id, summary.group.name),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(16),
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
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(9),
                  child: category != null
                      ? SvgPicture.asset(category.assetPath)
                      : Icon(
                          Icons.account_balance_wallet_outlined,
                          color: AppTheme.primaryColor,
                          size: 20,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.group.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        summary.group.type.name == 'income'
                            ? 'Income group'
                            : 'Expenses group',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.greyColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: badgeColor,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, color: AppTheme.greyTint1, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: AppTheme.backgroundColor,
                valueColor: AlwaysStoppedAnimation(
                  over ? AppTheme.accentColor : AppTheme.primaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading placeholder for [FinanceGroupsSection].
class FinanceGroupsSectionShimmer extends StatelessWidget {
  const FinanceGroupsSectionShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _ShimmerBox(width: 90, height: 20, radius: 6),
              _ShimmerBox(width: 52, height: 14, radius: 6),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 3,
          itemBuilder: (context, index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ShimmerBox(width: 120, height: 16),
                            SizedBox(height: 6),
                            _ShimmerBox(width: 70, height: 12),
                          ],
                        ),
                      ),
                      _ShimmerBox(width: 80, height: 22, radius: 999),
                    ],
                  ),
                  SizedBox(height: 12),
                  _ShimmerBox(width: double.infinity, height: 6, radius: 999),
                ],
              ),
            );
          },
        ),
      ],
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
