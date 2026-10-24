import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../theme/app_theme.dart';
import '../controllers/create_finance_group_controller.dart';
import '../models/finance_group_model.dart';
import 'finance_category_picker_sheet.dart';

/// Group Type section — category icon picker + Expenses/Income
/// dropdown toggle.
class FinanceGroupTypeField extends GetView<CreateFinanceGroupController> {
  const FinanceGroupTypeField({super.key});

  static String _typeLabel(FinanceGroupType type) =>
      type == FinanceGroupType.expenses ? 'Expenses' : 'Income';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Group Type',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Category icon picker — opens a bottom sheet
            Obx(() {
              final category = controller.selectedCategory.value;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final result = await FinanceCategoryPickerSheet.show(
                    context,
                    selected: category,
                  );
                  if (result != null) {
                    controller.selectCategory(result);
                  }
                },
                child: Container(
                  width: 54,
                  height: 54,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.dividerColor),
                  ),
                  child: category != null
                      ? SvgPicture.asset(category.assetPath)
                      : Icon(Icons.add, size: 22, color: AppTheme.greyColor),
                ),
              );
            }),
            const SizedBox(width: 8),
            Expanded(
              child: Obx(
                () => InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: controller.isEditMode ? null : controller.toggleType,
                  child: Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: controller.typeOpen.value
                            ? AppTheme.primaryColor
                            : AppTheme.dividerColor,
                        width: controller.typeOpen.value ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _typeLabel(controller.type.value),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: controller.isEditMode
                                ? AppTheme.greyColor
                                : AppTheme.textColor,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          controller.isEditMode
                              ? Icons.lock_outline_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: controller.isEditMode ? 20 : 24,
                          color: controller.isEditMode
                              ? AppTheme.greyTint1
                              : AppTheme.greyColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (controller.isEditMode) ...[
          const SizedBox(height: 6),
          Text(
            'Group type cannot be changed after creation.',
            style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
          ),
        ],
        Obx(
          () => controller.typeOpen.value
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.dividerColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: FinanceGroupType.values.map((t) {
                        final selected = t == controller.type.value;
                        return InkWell(
                          onTap: () => controller.selectType(t),
                          child: Container(
                            width: double.infinity,
                            color: selected
                                ? AppTheme.primaryColor.withValues(alpha: 0.08)
                                : Colors.transparent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Text(
                              _typeLabel(t),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
