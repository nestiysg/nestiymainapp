import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../theme/app_theme.dart';
import '../controllers/add_finance_item_controller.dart';
import 'finance_section_header.dart';

/// Amount field with a currency-code prefix taken from the
/// currently-selected finance group.
class FinanceItemValueField extends GetView<AddFinanceItemController> {
  const FinanceItemValueField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FinanceSectionHeader(
          icon: Icons.payments_outlined,
          label: 'Value',
        ),
        Obx(() {
          final currency = controller.selectedGroup.value?.currency;
          // InputDecorator suppresses any affix (prefixText, prefixIcon,
          // or prefix) whenever the field is empty and unfocused with a
          // hintText set — it shows the hint as a full-width placeholder
          // in that state instead. The only reliable fix is to render the
          // currency code as a plain sibling widget, outside the
          // decoration entirely, inside our own bordered box.
          return TextFormField(
            controller: controller.amountController,
            validator: controller.validateAmount,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],

            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              // border: InputBorder.none,
              // focusedBorder: InputBorder.none,
              // enabledBorder: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              hintText: '0.00',
              hintStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.greyTint1,
              ),
              errorStyle: const TextStyle(fontSize: 11, height: 1.2),
              filled: false,
              prefixIconConstraints: const BoxConstraints(
                // minWidth: 80,
                minHeight: 0,
              ),
              prefixIcon: Container(
                padding: const EdgeInsets.only(left: 12, right: 4),
                child: Text(
                  currency ?? '',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.greyColor,
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
