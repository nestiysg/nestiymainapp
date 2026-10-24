import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_theme.dart';
import '../../finance/models/finance_group_model.dart';
import '../controllers/add_finance_item_controller.dart';

/// Expenses / Income segmented toggle at the top of the Add Finance
/// Item page.
class FinanceItemTypeToggle extends GetView<AddFinanceItemController> {
  const FinanceItemTypeToggle({super.key});

  String _label(FinanceGroupType type) =>
      type == FinanceGroupType.expenses ? 'Expenses' : 'Income';

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: FinanceGroupType.values.map((t) {
            final selected = t == controller.type.value;
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(9),
                onTap: () => controller.selectType(t),
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 3,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _label(t),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: selected ? AppTheme.textColor : AppTheme.greyColor,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
