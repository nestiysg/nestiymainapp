import 'package:flutter/material.dart';

import '../../../shared/widgets/custom_button.dart';
import '../../../theme/app_theme.dart';

/// What to delete when the transaction being removed is recurring.
enum RecurringDeleteScope { onlyThis, thisAndFuture }

/// Confirmation dialog shown when deleting a recurring transaction —
/// lets the user choose between removing just this occurrence or
/// stopping the whole series going forward. Past occurrences are never
/// affected by either choice, which the dialog says explicitly since
/// nothing elsewhere in the flow makes that clear.
class RecurringDeleteDialog extends StatelessWidget {
  const RecurringDeleteDialog({super.key, required this.itemTitle});

  final String itemTitle;

  static Future<RecurringDeleteScope?> show(
    BuildContext context,
    String itemTitle,
  ) {
    return showDialog<RecurringDeleteScope>(
      context: context,
      barrierDismissible: true,
      builder: (_) => RecurringDeleteDialog(itemTitle: itemTitle),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.accentColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.event_repeat_rounded,
                color: AppTheme.accentColor,
                size: 26,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Delete Recurring Transaction',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              '"$itemTitle" repeats automatically. What would you like to '
              'delete? Past transactions are never affected either way.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.greyColor,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            CustomButton(
              label: 'Only This Transaction',
              variant: ButtonVariant.secondary,
              height: 48,
              onPressed: () => Navigator.of(
                context,
              ).pop(RecurringDeleteScope.onlyThis),
            ),
            const SizedBox(height: 10),
            CustomButton(
              label: 'This & All Future',
              variant: ButtonVariant.primary,
              height: 48,
              backgroundColor: AppTheme.accentColor,
              onPressed: () => Navigator.of(
                context,
              ).pop(RecurringDeleteScope.thisAndFuture),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppTheme.greyColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
