import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/custom_textfield.dart';
import '../controllers/add_finance_item_controller.dart';
import 'finance_section_header.dart';

/// Required free-text note field ("What was this for?").
class FinanceItemInfoField extends GetView<AddFinanceItemController> {
  const FinanceItemInfoField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FinanceSectionHeader(icon: Icons.notes_rounded, label: 'Info'),
        CustomTextField(
          controller: controller.noteController,
          hint: 'What was this for? e.g. Weekly market run',
          maxLines: 3,
          minLines: 3,
          validator: controller.validateNote,
          autovalidateMode: AutovalidateMode.onUserInteraction,
        ),
      ],
    );
  }
}
