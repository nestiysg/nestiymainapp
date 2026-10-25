import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_textfield.dart';
import '../../../theme/app_theme.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../controllers/groups_controller.dart';
import '../widgets/group_card.dart';
import '../widgets/groups_empty_state.dart';
import '../widgets/low_stock_alert_card.dart';
import '../widgets/quick_qr_scan_card.dart';
import '../../../shared/widgets/nestiy.dart';
import '../../../shared/services/family_service.dart';

class GroupsPage extends GetView<GroupsController> {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardController = Get.find<DashboardController>();

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: controller.refresh,
            color: AppTheme.primaryColor,
            child: SingleChildScrollView(
              controller: controller.scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // ── Header ──────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(
                              alpha: 0.1,
                            ),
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
                            'Grocery',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textColor,
                            ),
                          ),
                        ),
                        Obx(
                          () => _HeaderIconButton(
                            icon: Icons.shopping_cart_outlined,
                            tooltip: 'Shopping list',
                            badge: dashboardController.lowStockCount.value,
                            onTap: () =>
                                Get.toNamed(Routes.CATEGORY_LOW_STOCK),
                          ),
                        ),
                        // Family members can only change quantities.
                        Obx(
                          () => !Get.find<FamilyService>().canEdit
                              ? const SizedBox.shrink()
                              : Row(
                                  children: [
                                    const SizedBox(width: 8),
                                    _HeaderIconButton(
                                      icon: Icons.create_new_folder_outlined,
                                      tooltip: 'New group',
                                      onTap: () async {
                                        final created = await Get.toNamed(
                                          Routes.CREATE_GROUP,
                                        );
                                        if (created == true) controller.refresh();
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    _HeaderIconButton(
                                      icon: Icons.add_circle_outline,
                                      tooltip: 'New item',
                                      onTap: () async {
                                        final added = await Get.toNamed(Routes.ADD_ITEM);
                                        if (added == true) controller.refresh();
                                      },
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),

                  // ── Search bar ──────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.defaultPadding,
                      0,
                      AppConstants.defaultPadding,
                      8,
                    ),
                    child: CustomTextField(
                      controller: controller.searchController,
                      hint: 'Search groups...',
                      prefixIcon: Icon(Icons.search, color: AppTheme.greyTint1),
                      fillColor: AppTheme.white,
                    ),
                  ),

                  Obx(() {
                    final family = Get.find<FamilyService>();
                    if (!family.isMember) return const SizedBox.shrink();
                    return NestiyTip(
                      id: 'family_member_${family.status.value?.owner?.id ?? 0}',
                      pose: NestiyPose.wink,
                      title: 'You’re in ${family.status.value?.owner?.displayName ?? 'a'}’s family',
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      message:
                          'As a member you can update how many of each item there are, for example after '
                          'shopping. Ask the family owner or an admin to add or change items.',
                    );
                  }),
                  const NestiyTip(
                    id: 'grocery_groups',
                    margin: EdgeInsets.fromLTRB(16, 0, 16, 8),
                    message:
                        'Make a group for each place you keep things, like Fridge or Pantry. '
                        'Inside a group, give each item a low-stock limit and I’ll put it on '
                        'your shopping list when it runs low.',
                  ),

                  // ── Low Stock Alert ───────────────────────────
                  Obx(() {
                    final count = dashboardController.lowStockCount.value;
                    final items = dashboardController.lowStockItems.toList();

                    if (count == 0) return const SizedBox.shrink();
                    return LowStockAlertCard(
                      lowStockCount: count,
                      items: items,
                    );
                  }),

                  // ── List ───────────────────────────────────────
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final groups = controller.groups;

                    if (groups.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: GroupsEmptyState(
                          isFiltered: controller.searchQuery.value.isNotEmpty,
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.defaultPadding,
                        vertical: 8,
                      ),
                      itemCount:
                          groups.length +
                          (controller.isLoadingMore.value ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == groups.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final groupObj = groups[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Dismissible(
                            key: Key(groupObj.id),
                            direction: Get.find<FamilyService>().canEdit
                                ? DismissDirection.endToStart
                                : DismissDirection.none,
                            confirmDismiss: (direction) async {
                              final result = await showDialog<bool>(
                                context: context,
                                barrierDismissible: true,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Group'),
                                  content: Text(
                                    'Are you sure you want to delete "${groupObj.name}"? This cannot be undone.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (result == true) {
                                await controller.deleteGroup(groupObj.id);
                                return true;
                              }
                              return false;
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            child: GroupCard(group: groupObj),
                          ),
                        );
                      },
                    );
                  }),

                  // ── Quick QR Scan ────────────────────────────
                  const QuickQRScanCard(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    this.icon,
    this.assetPath,
    this.tooltip,
    this.badge = 0,
    required this.onTap,
  }) : assert(icon != null || assetPath != null);

  final IconData? icon;
  final String? assetPath;
  final String? tooltip;

  /// A small red count in the corner (e.g. items on the shopping list).
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final button = InkWell(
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
          child: icon != null
              ? Icon(icon, color: AppTheme.primaryColor, size: 22)
              : SvgPicture.asset(assetPath!, height: 24, width: 24),
        ),
      ),
    );
    final withBadge = badge <= 0
        ? button
        : Stack(
            clipBehavior: Clip.none,
            children: [
              button,
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppTheme.backgroundColor, width: 1.5),
                  ),
                  child: Text(
                    badge > 99 ? '99+' : '$badge',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          );
    return tooltip == null ? withBadge : Tooltip(message: tooltip!, child: withBadge);
  }
}
