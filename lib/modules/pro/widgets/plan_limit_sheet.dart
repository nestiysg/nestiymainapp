import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/nestiy.dart';
import '../../../theme/app_theme.dart';
import '../services/pro_service.dart';

/// Shown when nestiy.com refuses a save because the free plan's limit was
/// reached (`code: plan_limit`): Nestiy explains, with the way to Pro.
Future<void> showPlanLimit(ApiException e) {
  final title = switch (e.data?['limit']) {
    'grocery_groups' => 'That’s all your grocery groups',
    'grocery_items' => 'This group is full',
    'grocery_family' => 'Your family is full',
    'grocery_searches' => 'That’s this month’s Ask Nestiy searches',
    _ => 'You’ve reached your plan’s limit',
  };
  final pro = Get.find<ProService>();
  pro.refreshPlan();
  // Only the family owner's Pro lifts a family's limits, so members just get the explanation.
  final canBuy = inAppPurchaseAvailable && (pro.plan.value?.isFamilyOwner ?? true);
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
            const NestiyImage(NestiyPose.thinking, size: 110),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.textColor),
            ),
            const SizedBox(height: 8),
            Text(
              e.message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppTheme.greyColor, height: 1.4),
            ),
            const SizedBox(height: 20),
            if (canBuy) ...[
              CustomButton(
                label: 'See Nestiy Pro',
                prefixIcon: const Icon(Icons.workspace_premium_rounded),
                onPressed: () {
                  Get.back();
                  Get.toNamed(Routes.PRO);
                },
              ),
              const SizedBox(height: 8),
            ],
            CustomButton(
              label: canBuy ? 'Not now' : 'OK',
              variant: canBuy ? ButtonVariant.text : ButtonVariant.primary,
              onPressed: () => Get.back(),
            ),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
  );
}

/// Shows the plan-limit sheet when [e] is nestiy.com's `plan_limit` refusal.
/// Returns true when it did, so the caller skips its own error message.
bool showIfPlanLimit(Object e) {
  if (e is ApiException && e.isPlanLimit) {
    showPlanLimit(e);
    return true;
  }
  return false;
}
