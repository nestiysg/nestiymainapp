import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../theme/app_theme.dart';
import '../../finance/models/finance_group_model.dart';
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
import '../../../shared/widgets/nestiy.dart';

class FinanceItemsListPage extends GetView<FinanceItemsController> {
  const FinanceItemsListPage({super.key});

  String _titleFor(FinanceItemModel item) =>
      (item.note ?? '').trim().isNotEmpty ? item.note!.trim() : (item.groupName.isNotEmpty ? item.groupName : 'Transaction');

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
            const NestiyTip(
              id: 'finance_items',
              margin: EdgeInsets.fromLTRB(16, 0, 16, 8),
              message:
                  'Each day starts with its total. Tap a transaction to edit it, or swipe '
                  'left to delete. The repeat icon at the top lists your recurring ones.',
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

                // Newest-first transactions with each day's total above
                // that day's rows. Search results are sorted by note or
                // code instead of date, so they stay a plain list.
                final current = controller.searchQuery.value.isEmpty
                    ? _withDayTotals(items)
                    : <Object>[...items];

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
                        current.length +
                        (controller.hasMore.value ? 1 : 0),
                    separatorBuilder: (context, index) =>
                        Divider(height: 1, color: AppTheme.dividerColor),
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

                      if (i == current.length) {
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

                      final row = current[i];
                      if (row is _DayTotal) return _DayTotalRow(row);
                      return _deletableRow(context, row as FinanceItemModel);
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

/// Inserts a [_DayTotal] before the first transaction of each day.
/// Totals cover the transactions loaded so far; the last day on the
/// screen grows as more pages load.
List<Object> _withDayTotals(List<FinanceItemModel> items) {
  final rows = <Object>[];
  _DayTotal? day;
  for (final item in items) {
    final date = DateUtils.dateOnly(item.date);
    if (day == null || day.date != date) {
      day = _DayTotal(
        date: date,
        currency: item.currency,
        isExpense: item.type == FinanceGroupType.expenses,
      );
      rows.add(day);
    }
    day.total += item.amount;
    rows.add(item);
  }
  return rows;
}

class _DayTotal {
  _DayTotal({required this.date, required this.currency, required this.isExpense});

  final DateTime date;
  final String currency;
  final bool isExpense;
  double total = 0;
}

/// The day's date and total, above that day's transactions.
class _DayTotalRow extends StatelessWidget {
  const _DayTotalRow(this.day);

  final _DayTotal day;

  static final _dateFormat = DateFormat('EEE, d MMM yyyy');
  static final _amountFormat = NumberFormat('#,##0.00');

  String get _label {
    final today = DateUtils.dateOnly(DateTime.now());
    if (day.date == today) return 'Today';
    if (day.date == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return _dateFormat.format(day.date);
  }

  @override
  Widget build(BuildContext context) {
    final color = day.isExpense ? AppTheme.accentColor : AppTheme.incomeColor;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      color: AppTheme.backgroundColor,
      child: Row(
        children: [
          Expanded(
            child: Text(
              _label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.greyColor,
              ),
            ),
          ),
          Text(
            '${day.isExpense ? 'Spent' : 'Received'} '
            '${day.currency} ${_amountFormat.format(day.total)}',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color),
          ),
        ],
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
