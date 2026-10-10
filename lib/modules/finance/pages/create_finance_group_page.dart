import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../theme/app_theme.dart';
import '../controllers/create_finance_group_controller.dart';
import '../widgets/finance_group_budget_card.dart';
import '../widgets/finance_group_id_field.dart';
import '../widgets/finance_group_name_field.dart';
import '../widgets/finance_group_save_button.dart';
import '../widgets/finance_group_type_field.dart';

class CreateFinanceGroupPage extends GetView<CreateFinanceGroupController> {
  const CreateFinanceGroupPage({super.key});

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
                    children: [
                      const SizedBox(height: 8),

                      // ── Description ───────────────────────────────
                      Text(
                        controller.isEditMode
                            ? 'Edit your finance group details. The group type can\'t be changed after creation.'
                            : 'Create a new finance group to track spending or earnings. Groups help you set budgets and see where money moves.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.greyColor,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 28),

                      const FinanceGroupNameField(),
                      const SizedBox(height: 24),

                      const FinanceGroupTypeField(),
                      const SizedBox(height: 24),

                      const FinanceGroupBudgetCard(),
                      const SizedBox(height: 24),

                      const FinanceGroupIdField(),
                    ],
                  ),
                ),
              ),
              const FinanceGroupSaveButton(),
            ],
          ),
        ),
      ),
    );
  }
}
