import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../theme/theme.dart';
import '../controllers/finance_controller.dart';
import '../widgets/finance_alert_card.dart';
import '../widgets/finance_custom_range_chip.dart';
import '../widgets/finance_groups_section.dart';
import '../widgets/finance_period_nav_strip.dart';
import '../widgets/finance_period_selector.dart';

class FinancePage extends GetView<FinanceController> {
  const FinancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.fetchFinanceData,
      color: AppTheme.primaryColor,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/images/logo.svg',
                            height: 24,
                            width: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Finances',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      _HeaderIconButton(
                        icon: Icons.create_new_folder_outlined,
                        onTap: () => Get.toNamed(Routes.CREATE_FINANCE_GROUP),
                      ),
                      const SizedBox(width: 8),
                      _HeaderIconButton(
                        icon: Icons.add_circle_outline,
                        onTap: () => Get.toNamed(Routes.ADD_FINANCE_ITEM),
                      ),
                    ],
                  ),
                ),

                const FinancePeriodSelector(),
                const FinancePeriodNavStrip(),
                const FinanceCustomRangeChip(),
                const SizedBox(height: 8),

                // Alert Card
                Obx(
                  () => FinanceAlertCard(
                    overLimitSummaries: controller.overLimitSummaries,
                  ),
                ),

                // Groups Section (shimmer / empty / list)
                Obx(() {
                  final showShimmer =
                      controller.isLoading.value &&
                      controller.groupSummaries.isEmpty;

                  if (showShimmer) {
                    return const FinanceGroupsSectionShimmer();
                  }

                  if (controller.groupSummaries.isEmpty) {
                    return const _FinanceEmptyState();
                  }

                  return FinanceGroupsSection(
                    summaries: controller.groupSummaries,
                    onDeleteGroup: controller.deleteGroup,
                    onReorder: controller.reorderGroups,
                  );
                }),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FinanceEmptyState extends StatelessWidget {
  const _FinanceEmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 56,
              color: AppTheme.greyTint1,
            ),
            const SizedBox(height: 16),
            Text(
              'No finance groups yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.greyColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tap the folder icon above to start tracking a budget or target.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppTheme.greyTint1),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Icon(icon, color: AppTheme.primaryColor, size: 22),
        ),
      ),
    );
  }
}
