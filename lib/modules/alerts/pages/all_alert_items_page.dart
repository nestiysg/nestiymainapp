import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/custom_amount_adjust_dialog.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../theme/app_theme.dart';
import '../../group_items/widgets/group_item_card.dart';
import '../../group_items/widgets/group_items_empty_state.dart';
import '../../items/models/item_model.dart';
import '../controllers/alerts_controller.dart';

class AllAlertItemsPage extends GetView<AlertsController> {
  const AllAlertItemsPage({super.key});

  Future<void> _openAmountDialog({
    required BuildContext context,
    required ItemModel item,
    required bool isQty,
  }) async {
    final fieldName = isQty ? 'Quantity' : 'Limit';
    final currentValue = isQty ? item.currentStock : item.lowStockLimit;

    final updatedValue = await CustomAmountAdjustDialog.show(
      context: context,
      title: 'Update $fieldName',
      fieldName: fieldName,
      initialValue: currentValue,
    );

    if (updatedValue == null || updatedValue == currentValue) return;

    if (isQty) {
      await controller.updateItemQuantity(item: item, newQty: updatedValue);
    } else {
      await controller.updateItemLimit(item: item, newLimit: updatedValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(
        leadingIcon: Icons.arrow_back,
        title: 'All Alerts',
        leadingOnTap: () => Get.back(),
      ),
      body: Obx(() {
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              color: AppTheme.white,
              child: Text(
                '${alertItems.length} alert items',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.greyColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: AppTheme.white,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'ITEM DETAILS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.greyColor,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      'QTY',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.greyColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    controller.fetchAllLowStockAlerts(refresh: true),
                color: AppTheme.primaryColor,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount:
                      alertItems.length +
                      (controller.isAlertsLoadingMore.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == alertItems.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final item = alertItems[index];

                    if (index >= alertItems.length - 2 &&
                        controller.alertsHasMore.value &&
                        !controller.isAlertsLoadingMore.value) {
                      controller.loadMoreAlertItems();
                    }

                    return GroupItemCard(
                      item: item,
                      displayField: GroupItemCardField.quantity,
                      onValueTap: () => _openAmountDialog(
                        context: context,
                        item: item,
                        isQty: true,
                      ),
                      onReset: () => controller.updateItemQuantity(
                        item: item,
                        newQty: 0,
                      ),
                      onFillToLimit: () => controller.updateItemQuantity(
                        item: item,
                        newQty: item.lowStockLimit,
                      ),
                      onDetailsTap: () => controller.onItemCardTap(item),
                      hideLowStockBadge: true,
                    );
                  },
                  separatorBuilder: (context, index) =>
                      Divider(height: 1, color: AppTheme.dividerColor),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
