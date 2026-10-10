import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/custom_searchable_dropdown_field.dart';
import '../../finance/models/finance_group_model.dart';
import '../controllers/add_finance_item_controller.dart';
import 'finance_section_header.dart';

/// Group picker — searchable dropdown, filtered to the selected
/// Expenses/Income type.
class FinanceItemGroupField extends GetView<AddFinanceItemController> {
  const FinanceItemGroupField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FinanceSectionHeader(
          icon: Icons.account_tree_outlined,
          label: 'Group',
        ),
        Obx(
          () => CustomSearchableDropdownField<FinanceGroupModel>(
            hint: controller.filteredGroups.isEmpty
                ? 'No groups available'
                : 'Select a group',
            sheetTitle: 'Select Group',
            searchHint: 'Search groups...',
            value: controller.selectedGroup.value,
            isLoading: controller.isFetchingGroups.value,
            enabled: controller.filteredGroups.isNotEmpty,
            errorText: controller.isGroupError.value
                ? 'Please select a group'
                : null,
            items: controller.filteredGroups,
            displayStringForOption: (g) => g.name,
            onChanged: controller.onGroupChanged,
          ),
        ),
      ],
    );
  }
}
