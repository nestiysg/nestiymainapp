import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../theme/app_theme.dart';
import '../controllers/finance_items_controller.dart';
import '../models/finance_item_model.dart';
import '../models/upcoming_entry.dart';
import '../widgets/finance_budget_banner.dart';
import '../widgets/finance_item_row.dart';
import '../widgets/finance_item_search_field.dart';
import '../widgets/finance_items_empty_state.dart';
import '../widgets/finance_items_list_header.dart';
import '../widgets/recurring_delete_dialog.dart';
import '../widgets/upcoming_item_row.dart';

class FinanceItemsListPage extends GetView<FinanceItemsController> {
  const FinanceItemsListPage({super.key});

  String _titleFor(FinanceItemModel item) =>
      (item.note ?? '').trim().isNotEmpty ? item.note!.trim() : item.itemCode;

  Future<bool> _confirmSimpleDelete(
    BuildContext context,
    FinanceItemModel item,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text(
          'Are you sure you want to delete "${_titleFor(item)}"? This cannot be undone.',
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
      await controller.deleteItem(item);
      return true;
    }
    return false;
  }

  Future<bool> _confirmDelete(BuildContext context, FinanceItemModel item) async {
    if (!item.isRecurring || item.recurringRuleId == null) {
      return _confirmSimpleDelete(context, item);
    }

    final scope = await RecurringDeleteDialog.show(context, _titleFor(item));
    if (scope == null) return false;

    await controller.deleteItem(
      item,
      stopRecurring: scope == RecurringDeleteScope.thisAndFuture,
    );
    return true;
  }

  Widget _deletableRow(BuildContext context, FinanceItemModel item) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(context, item),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white, size: 28),
      ),
      child: FinanceItemRow(
        item: item,
        onTap: () => controller.onItemTap(item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Obx(
            () => CustomAppBar(
              leadingIcon: Icons.arrow_back,
              title: controller.group.value?.name ?? controller.groupName,
              leadingOnTap: () => Get.back(),
              actionIcon: Icons.edit_outlined,
              actionOnTap: controller.onEditGroupTap,
              secondaryActionIcon: Icons.event_repeat_outlined,
              secondaryActionOnTap: () => Get.toNamed(
                Routes.RECURRING_RULES,
                arguments: {
                  'groupId': controller.groupId,
                  'groupName':
                      controller.group.value?.name ?? controller.groupName,
                },
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: controller.onAddItemTap,
          backgroundColor: AppTheme.primaryColor,
          shape: const CircleBorder(),
          elevation: 2,
          child: const Icon(Icons.add, color: Colors.white),
        ),
        body: Column(
          children: [
            FinanceItemSearchField(
              controller: controller.searchController,
              onSubmitted: (_) => controller.onSearchTap(),
            ),
            const FinanceBudgetBanner(),
            const FinanceItemsListHeader(),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                final upcoming = controller.upcomingEntries;
                final items = controller.items;

                if (items.isEmpty && upcoming.isEmpty) {
                  return FinanceItemsEmptyState(
                    isSearchFiltered: controller.searchQuery.value.isNotEmpty,
                  );
                }

                final upcomingCount = upcoming.length;
                // Only label the two groups when both are present —
                // with nothing upcoming, the plain list needs no
                // "Current" header to disambiguate it from anything.
                final showSectionLabels = upcomingCount > 0 && items.isNotEmpty;
                final upcomingHeaderCount = upcomingCount > 0 ? 1 : 0;
                final currentHeaderCount = showSectionLabels ? 1 : 0;

                return RefreshIndicator(
                  onRefresh: controller.refresh,
                  color: AppTheme.primaryColor,
                  child: ListView.separated(
                    itemCount:
                        upcomingHeaderCount +
                        upcomingCount +
                        currentHeaderCount +
                        items.length +
                        (controller.hasMore.value ? 1 : 0),
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1, color: AppTheme.dividerColor),
                    itemBuilder: (context, index) {
                      var i = index;

                      if (upcomingHeaderCount > 0) {
                        if (i == 0) return const _SectionLabel('Upcoming');
                        i -= upcomingHeaderCount;
                      }

                      if (i < upcomingCount) {
                        return switch (upcoming[i]) {
                          UpcomingEntryItem(item: final item) =>
                            _deletableRow(context, item),
                          UpcomingEntryOccurrence(occurrence: final occurrence) =>
                            UpcomingItemRow(occurrence: occurrence),
                        };
                      }
                      i -= upcomingCount;

                      if (currentHeaderCount > 0) {
                        if (i == 0) return const _SectionLabel('Current');
                        i -= currentHeaderCount;
                      }

                      if (i == items.length) {
                        controller.loadMore();
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: Obx(
                              () => controller.isLoadingMore.value
                                  ? const CircularProgressIndicator()
                                  : const SizedBox.shrink(),
                            ),
                          ),
                        );
                      }

                      return _deletableRow(context, items[i]);
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small "Upcoming" / "Current" label separating the two groups of
/// rows in the item details list — only shown when both are present.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      color: AppTheme.white,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: AppTheme.greyColor,
        ),
      ),
    );
  }
}
