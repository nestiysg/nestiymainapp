import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/add_finance_item_controller.dart';
import 'finance_bill_picker_card.dart';
import 'finance_section_header.dart';

/// Receipt/bill photo picker section.
class FinanceItemBillField extends GetView<AddFinanceItemController> {
  const FinanceItemBillField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FinanceSectionHeader(
          icon: Icons.receipt_long_outlined,
          label: 'Bill',
        ),
        Obx(
          () => FinanceBillPickerCard(
            localFile: controller.pendingLocalImage.value,
            remoteUrl: controller.remoteImageUrl.value,
            isUploading: controller.isImageBusy.value,
            onPickFromGallery: controller.pickImageFromGallery,
            onPickFromCamera: controller.pickImageFromCamera,
            onRemove: controller.removeImage,
          ),
        ),
      ],
    );
  }
}
