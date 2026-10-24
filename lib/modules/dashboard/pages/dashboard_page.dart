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
import '../../../shared/widgets/nestiy.dart';
import '../../auth/services/auth_service.dart';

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
                        child: Text(
                          'My Grocery',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Nestiy says hello and what needs attention.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _NestiyGreeting(
                    onTap: () => navController.changePage(1),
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
          const NestiyImage(NestiyPose.sleeping, size: 84),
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
          const NestiyImage(NestiyPose.sleeping, size: 84),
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

/// Nestiy greets the person and says whether anything is running low.
class _NestiyGreeting extends GetView<DashboardController> {
  const _NestiyGreeting({required this.onTap});

  final VoidCallback onTap;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthService>();
    return Obx(() {
      final name = (auth.user.value?.displayName ?? '').split(' ').first;
      final low = controller.lowStockCount.value;
      final total = controller.totalItemsCount.value;
      final String message;
      final NestiyPose pose;
      if (controller.isLoading.value && total == 0) {
        message = 'Let me check your home…';
        pose = NestiyPose.thinking;
      } else if (total == 0) {
        message = 'I’m Nestiy, your home helper. Start by adding a grocery group, and I’ll watch your stock for you.';
        pose = NestiyPose.hello;
      } else if (low > 0) {
        message = low == 1
            ? '1 item is running low. Tap to see your shopping list.'
            : '$low items are running low. Tap to see your shopping list.';
        pose = NestiyPose.pointing;
      } else {
        message = 'Everything is stocked. Nice work!';
        pose = NestiyPose.wink;
      }
      return Material(
        color: AppTheme.soft(AppTheme.primaryColor, 0.10),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 16, 6),
            child: Row(
              children: [
                NestiyImage(pose, size: 76, float: true),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? '$_greeting!' : '$_greeting, $name!',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textColor),
                      ),
                      const SizedBox(height: 3),
                      Text(message, style: TextStyle(fontSize: 13, height: 1.4, color: AppTheme.greyColor)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
