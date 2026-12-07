import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/custom_app_bar.dart';
import '../../../theme/app_theme.dart';
import '../../group_items/widgets/group_item_card.dart';
import '../../group_items/widgets/group_items_empty_state.dart';
import '../controllers/alerts_controller.dart';
import '../../../shared/widgets/glass_background.dart';

class AllAlertItemsPage extends GetView<AlertsController> {
  const AllAlertItemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(leadingIcon: Icons.arrow_back, title: 'All Alerts', leadingOnTap: () => Get.back()),
      body: GlassBackground(
        child: Obx(() {
          final alertItems = controller.allAlertItems;

          if (controller.isAlertsLoading.value && alertItems.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (alertItems.isEmpty) {
            return const GroupItemsEmptyState(isSearchFiltered: false, allStocked: true);
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Text(
                  '${alertItems.length} alert items',
                  style: TextStyle(fontSize: 13, color: AppTheme.greyColor, fontWeight: FontWeight.w600),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'ITEM DETAILS',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.greyColor),
                      ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        'STATUS',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.greyColor),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => controller.fetchAllLowStockAlerts(refresh: true),
                  color: AppTheme.primaryColor,
                  child: Container(
                    // Glass theme (final): the list's rows together in one glass card.
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    decoration: AppTheme.glass(radius: 20),
                    clipBehavior: Clip.antiAlias,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: alertItems.length + (controller.isAlertsLoadingMore.value ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == alertItems.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final item = alertItems[index];

                        if (index >= alertItems.length - 2 && controller.alertsHasMore.value && !controller.isAlertsLoadingMore.value) {
                          controller.loadMoreAlertItems();
                        }

                        return GroupItemCard(
                          item: item,
                          onAvailableChanged: (v) => controller.setAvailable(item, v),
                          onDetailsTap: () => controller.onItemCardTap(item),
                        );
                      },
                      separatorBuilder: (context, index) =>
                          Divider(height: 1, indent: 14, endIndent: 14, color: AppTheme.dividerColor.withValues(alpha: 0.6)),
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
