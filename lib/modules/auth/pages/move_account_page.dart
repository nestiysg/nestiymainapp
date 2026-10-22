// lib/modules/auth/pages/move_account_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../theme/theme.dart';
import '../controllers/move_account_controller.dart';

/// Shown once after updating from version 1: the account moves to nestiy.com.
class MoveAccountPage extends GetView<MoveAccountController> {
  const MoveAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Container(
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryColor.withValues(alpha: 0.05), AppTheme.white],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 32, offset: const Offset(0, 8))],
                  ),
                  child: Obx(() {
                    switch (controller.step.value) {
                      case MoveStep.working:
                        return _working();
                      case MoveStep.needsProof:
                        return _needsProof();
                      case MoveStep.problem:
                        return _problem();
                    }
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _icon(IconData icon) => Container(
    width: 80,
    height: 80,
    decoration: BoxDecoration(color: AppTheme.primaryColor.withValues(alpha: 0.12), shape: BoxShape.circle),
    child: Center(child: Icon(icon, size: 38, color: AppTheme.primaryColor)),
  );

  Widget _title(String text) => Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold));

  Widget _body(String text) =>
      Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppTheme.greyColor, height: 1.5));

  Widget _message() => Obx(
    () => controller.message.value.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(controller.message.value, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red, fontSize: 13)),
          ),
  );

  Widget _working() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _icon(Icons.cloud_sync_outlined),
      const SizedBox(height: 24),
      _title('Updating your account'),
      const SizedBox(height: 8),
      _body('Nestiy now keeps your lists and budgets on nestiy.com. Moving your account and data… This only happens once.'),
      const SizedBox(height: 24),
      const CircularProgressIndicator(),
    ],
  );

  Widget _needsProof() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _icon(Icons.verified_user_outlined),
      const SizedBox(height: 24),
      _title('Confirm it’s you'),
      const SizedBox(height: 8),
      Obx(
        () => _body(
          '${controller.email.value} already has a nestiy.com account. To bring your app data into it, '
          'enter that account’s password${controller.emailSent.value ? ', or the 6-digit code we just emailed you' : ''}.',
        ),
      ),
      const SizedBox(height: 24),
      CustomTextField(
        headerText: 'nestiy.com password',
        hint: 'Password',
        controller: controller.passwordController,
        obscureText: true,
        textInputAction: TextInputAction.done,
        prefixIcon: Icon(Icons.lock_outline, color: AppTheme.greyTint1),
        onFieldSubmitted: (_) => controller.confirmWithPassword(),
      ),
      const SizedBox(height: 16),
      Obx(() => CustomButton(label: 'Continue with password', isLoading: controller.isBusy.value, onPressed: controller.confirmWithPassword)),
      const SizedBox(height: 24),
      Divider(color: AppTheme.dividerColor),
      const SizedBox(height: 16),
      CustomTextField(
        headerText: 'Code from the email',
        hint: '6 digits',
        controller: controller.codeController,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        prefixIcon: Icon(Icons.mark_email_read_outlined, color: AppTheme.greyTint1),
        onFieldSubmitted: (_) => controller.confirmWithCode(),
      ),
      const SizedBox(height: 16),
      Obx(() => CustomButton(label: 'Continue with code', isLoading: controller.isBusy.value, onPressed: controller.confirmWithCode)),
      TextButton(onPressed: controller.sendCode, child: const Text('Email me a code')),
      _message(),
      const SizedBox(height: 8),
      TextButton(
        onPressed: controller.signInInstead,
        child: Text('Sign in a different way', style: TextStyle(color: AppTheme.greyColor)),
      ),
    ],
  );

  Widget _problem() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _icon(Icons.wifi_off_rounded),
      const SizedBox(height: 24),
      _title('We couldn’t update your account yet'),
      _message(),
      const SizedBox(height: 24),
      Obx(() => CustomButton(label: 'Try again', isLoading: controller.isBusy.value, onPressed: controller.start)),
      const SizedBox(height: 8),
      TextButton(
        onPressed: controller.signInInstead,
        child: Text('Sign in with email, Google or Apple instead', style: TextStyle(color: AppTheme.greyColor)),
      ),
    ],
  );
}
