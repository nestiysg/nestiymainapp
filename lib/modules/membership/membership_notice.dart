import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/api_client.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/nestiy.dart';
import '../../theme/app_theme.dart';

/// Shown only when nestiy.com refuses a change because the account reached
/// one of its limits (`code: plan_limit`). Nestiy says which limit was
/// reached, plus the plain-text line [membershipNoticeAccountLine] (owner,
/// 1 Dec 2026, as every Nestiy app): not tappable, not a link. The app never
/// sells anything, names plans or prices, or says where to buy (App Review
/// 3.1.1 / 3.1.3(f)). The server's own message (which does) is not shown.
const membershipNoticeAccountLine = 'Manage your account at nestiy.com';

Future<void> showMembershipNotice(ApiException e) {
  final (title, message) = membershipNoticeText(e.data?['limit']);
  return Get.bottomSheet(
    SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const NestiyImage(NestiyPose.thinking),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.textColor),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppTheme.greyColor, height: 1.4),
            ),
            const SizedBox(height: 10),
            // plain text: not a link and not tappable
            Text(
              membershipNoticeAccountLine,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textColor),
            ),
            const SizedBox(height: 20),
            CustomButton(label: 'OK', onPressed: () => Get.back()),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
  );
}

/// Shows the notice when [e] is nestiy.com's limit answer. Returns true when
/// it did, so the caller skips its own error message.
bool showIfLimitReached(Object e) {
  if (e is ApiException && e.isPlanLimit) {
    showMembershipNotice(e);
    return true;
  }
  return false;
}

/// The notice's title and message for a limit nestiy.com reports. A family
/// works within its owner's account, so the wording fits members too.
(String, String) membershipNoticeText(Object? limit) => switch (limit) {
  'grocery_groups' => (
    'Grocery groups are full',
    'This account has reached its limit for grocery groups. You can delete a group you no longer need.',
  ),
  'grocery_items' => (
    'This group is full',
    'This account has reached its limit for items in one group. You can put the item in another group, '
        'or delete one you no longer need.',
  ),
  'grocery_family' => (
    'The family is full',
    'This account has reached its limit for family members. You can remove someone in Settings → Family.',
  ),
  'grocery_searches' => (
    'That’s all the searches for this month',
    'This account has reached this month’s limit for Ask Nestiy searches. They start again next month.',
  ),
  _ => ('This account has reached its limit', 'This can’t be added right now.'),
};
