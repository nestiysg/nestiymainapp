import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/custom_textfield.dart';
import '../controllers/create_finance_group_controller.dart';

/// Group Name input field.
class FinanceGroupNameField extends GetView<CreateFinanceGroupController> {
  const FinanceGroupNameField({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      headerText: 'Group Name',
      hint: 'e.g. Grocery, Outing, Salary',
      controller: controller.nameController,
      focusNode: controller.nameFocus,
      validator: controller.validateName,
      textInputAction: TextInputAction.done,
    );
  }
}
