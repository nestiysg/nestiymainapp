import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_theme.dart';
import '../controllers/create_finance_group_controller.dart';
import 'currency_picker_sheet.dart';

/// Currency picker — opens a searchable bottom sheet.
class FinanceGroupCurrencyField extends GetView<CreateFinanceGroupController> {
  const FinanceGroupCurrencyField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Currency',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppTheme.greyColor,
          ),
        ),
        const SizedBox(height: 6),
        Obx(
          () => InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final result = await CurrencyPickerSheet.show(
                context,
                selected: controller.currency.value,
              );
              if (result != null) {
                controller.selectCurrency(result);
              }
            },
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: Row(
                children: [
                  Text(
                    controller.currency.value.code,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: AppTheme.greyColor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
