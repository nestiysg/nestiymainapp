import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../theme/app_theme.dart';
import '../controllers/add_finance_item_controller.dart';

/// Pinned footer "Save Item" button.
class FinanceItemSaveButton extends GetView<AddFinanceItemController> {
  const FinanceItemSaveButton({super.key});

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
          prefixIcon: const Icon(
            Icons.save_rounded,
            color: Colors.white,
            size: 20,
          ),
          width: double.infinity,
          isLoading: controller.isLoading.value,
          onPressed: controller.saveItem,
        ),
      ),
    );
  }
}
