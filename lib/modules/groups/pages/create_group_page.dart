import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nestiy_mobile_app/shared/widgets/custom_app_bar.dart';

import '../../../../shared/constants/app_constants.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_textfield.dart';
import '../../../../theme/app_theme.dart';
import '../controllers/create_group_controller.dart';

class CreateGroupPage extends GetView<CreateGroupController> {
  const CreateGroupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.white,
        appBar: CustomAppBar(
          leadingIcon: Icons.arrow_back,
          title: 'Create Group',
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
                        'Create a new inventory group to organize your items. Groups help you track stock levels across different locations or categories.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.greyColor,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // ── Group Name ────────────────────────────────
                      CustomTextField(
                        headerText: 'Group Name',
                        hint: 'e.g. Kitchen Supplies, Warehouse A',
                        controller: controller.nameController,
                        focusNode: controller.nameFocus,
                        validator: controller.validateName,
                        textInputAction: TextInputAction.done,
                      ),
                      const SizedBox(height: 24),

                      // ── Group ID ──────────────────────────────────
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Group ID',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Auto-generated',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 56,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundColor,
                              borderRadius: BorderRadius.circular(
                                AppConstants.defaultBorderRadius,
                              ),
                              border: Border.all(color: AppTheme.dividerColor),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  controller.groupCode,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.greyColor,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.lock_outline_rounded,
                                  size: 20,
                                  color: AppTheme.greyTint1,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'This ID is unique and cannot be changed later.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.greyColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ── Save Button ───────────────────────────────────────
              Container(
                padding: EdgeInsets.fromLTRB(
                  AppConstants.defaultPadding,
                  12,
                  AppConstants.defaultPadding,
                  AppConstants.bottomPadding,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  border: Border(top: BorderSide(color: AppTheme.dividerColor)),
                ),
                child: Obx(
                  () => CustomButton(
                    label: 'Save Group',
                    prefixIcon: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 20,
                    ),
                    width: double.infinity,
                    isLoading: controller.isLoading.value,
                    onPressed: controller.saveGroup,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
