import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nestiy_mobile_app/shared/widgets/custom_app_bar.dart';

import '../../../../shared/constants/app_constants.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_textfield.dart';
import '../../../../theme/app_theme.dart';
import '../controllers/create_group_controller.dart';
import '../../../shared/widgets/glass_background.dart';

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
        body: GlassBackground(
          child: Form(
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
                  decoration: const BoxDecoration(),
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
      ),
    );
  }
}
