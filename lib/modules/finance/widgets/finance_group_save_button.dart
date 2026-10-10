import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../theme/app_theme.dart';
import '../controllers/create_finance_group_controller.dart';

/// Pinned footer "Save Group" button.
class FinanceGroupSaveButton extends GetView<CreateFinanceGroupController> {
  const FinanceGroupSaveButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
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
          label: controller.submitButtonLabel,
          prefixIcon: const Icon(Icons.check, color: Colors.white, size: 20),
          width: double.infinity,
          isLoading: controller.isLoading.value,
          onPressed: controller.saveGroup,
        ),
      ),
    );
  }
}
