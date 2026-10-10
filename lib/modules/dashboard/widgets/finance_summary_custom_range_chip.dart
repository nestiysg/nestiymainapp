import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../../finance/controllers/finance_controller.dart';

/// Shows the picked custom date range with an "Edit" shortcut back
/// into the date-range picker. Renders nothing unless the selected
/// period is [FinancePeriod.custom] with a range already picked.
class FinanceSummaryCustomRangeChip extends GetView<FinanceController> {
  const FinanceSummaryCustomRangeChip({super.key});

  static final _dateFormat = DateFormat('d MMM yyyy');

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.period.value != FinancePeriod.custom) {
        return const SizedBox.shrink();
      }
      final range = controller.customRange.value;
      if (range == null) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.event_outlined, size: 15, color: AppTheme.greyColor),
            const SizedBox(width: 8),
            Text(
              _dateFormat.format(range.start),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '→',
                style: TextStyle(fontSize: 12, color: AppTheme.greyTint1),
              ),
            ),
            Text(
              _dateFormat.format(range.end),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () =>
                  controller.selectPeriod(FinancePeriod.custom, context: context),
              child: Text(
                'Edit',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
