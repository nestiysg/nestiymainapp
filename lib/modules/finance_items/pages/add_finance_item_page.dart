import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../theme/app_theme.dart';
import '../controllers/add_finance_item_controller.dart';
import '../widgets/finance_item_bill_field.dart';
import '../widgets/finance_item_date_field.dart';
import '../widgets/finance_item_group_field.dart';
import '../widgets/finance_item_id_field.dart';
import '../widgets/finance_item_info_field.dart';
import '../widgets/finance_item_recurring_section.dart';
import '../widgets/finance_item_save_button.dart';
import '../widgets/finance_item_type_toggle.dart';
import '../widgets/finance_item_value_field.dart';

class AddFinanceItemPage extends GetView<AddFinanceItemController> {
  const AddFinanceItemPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.white,
        appBar: CustomAppBar(
          leadingIcon: Icons.arrow_back,
          title: controller.pageTitle,
          leadingOnTap: () => Get.back(),
        ),
        body: Form(
          key: controller.formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      FinanceItemTypeToggle(),
                      SizedBox(height: 20),
                      FinanceItemGroupField(),
                      SizedBox(height: 24),
                      FinanceItemValueField(),
                      SizedBox(height: 24),
                      FinanceItemInfoField(),
                      SizedBox(height: 24),
                      FinanceItemDateField(),
                      SizedBox(height: 24),
                      FinanceItemRecurringSection(),
                      SizedBox(height: 24),
                      FinanceItemBillField(),
                      SizedBox(height: 24),
                      FinanceItemIdField(),
                      SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              const FinanceItemSaveButton(),
            ],
          ),
        ),
      ),
    );
  }
}
