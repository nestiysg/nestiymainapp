import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../finance/controllers/finance_controller.dart';
import '../../home/controllers/nav_controller.dart';
import '../../../theme/app_theme.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/finance_summary_section.dart';
import '../widgets/finance_summary_shimmer.dart';
import '../widgets/grocery_summary_section.dart';
import '../widgets/grocery_summary_shimmer.dart';

class DashboardPage extends GetView<DashboardController> {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final navController = Get.find<NavController>();

    return RefreshIndicator(
      onRefresh: controller.fetchDashboardData,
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
                      Expanded(
                        child: const Text(
                          'Nestiy',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Groceries Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Obx(() {
                    final showShimmer =
                        controller.isLoading.value &&
                        controller.totalItemsCount.value == 0;

                    if (showShimmer) {
                      return const GrocerySummaryShimmer();
                    }

                    if (controller.totalItemsCount.value == 0) {
                      return const _GroceryEmptyState();
                    }

                    return GrocerySummarySection(
                      onSeeAll: () => navController.changePage(1),
                    );
                  }),
                ),
                const SizedBox(height: 16),

                // Finances Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Obx(() {
                    final financeController = Get.find<FinanceController>();
                    final showShimmer =
                        financeController.isLoading.value &&
                        financeController.groupSummaries.isEmpty;

                    if (showShimmer) {
                      return const FinanceSummaryShimmer();
                    }

                    if (financeController.groupSummaries.isEmpty) {
                      return const _FinanceEmptyState();
                    }

                    return FinanceSummarySection(
                      onSeeAll: () => navController.changePage(2),
                    );
                  }),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GroceryEmptyState extends StatelessWidget {
  const _GroceryEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 40,
            color: AppTheme.greyTint1,
          ),
          const SizedBox(height: 10),
          Text(
            'No grocery items yet',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.greyColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add items to your grocery groups to see stock levels here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppTheme.greyTint1),
          ),
        ],
      ),
    );
  }
}

class _FinanceEmptyState extends StatelessWidget {
  const _FinanceEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 40,
            color: AppTheme.greyTint1,
          ),
          const SizedBox(height: 10),
          Text(
            'No finance groups yet',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.greyColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add a finance group to see your income and expenses here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppTheme.greyTint1),
          ),
        ],
      ),
    );
  }
}
