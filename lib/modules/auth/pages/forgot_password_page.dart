// lib/modules/auth/pages/forgot_password_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../theme/theme.dart';
import '../../../routes/app_routes.dart';
import '../controllers/forgot_password_controller.dart';
import 'widgets/auth_scaffold.dart';

class ForgotPasswordPage extends GetView<ForgotPasswordController> {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Form(
        key: controller.formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── AppBar row ────────────────────────────
            Row(
              children: [
                InkWell(
                  onTap: () => Get.back(),
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.arrow_back, size: 22),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Password Reset',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 30),
              ],
            ),
            const SizedBox(height: 32),

            // ── Icon ──────────────────────────────────
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.lock_reset_rounded,
                  size: 38,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Heading ───────────────────────────────
            const Text(
              'Forgot password?',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Don't worry! It happens. Please enter the email address associated with your account.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.greyColor,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            // ── Email field ───────────────────────────
            CustomTextField(
              headerText: 'Email Address',
              hint: 'Enter your email',
              controller: controller.emailController,
              focusNode: controller.emailFocus,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              prefixIcon: Icon(Icons.email_outlined, color: AppTheme.greyTint1),
              validator: controller.validateEmail,
              onFieldSubmitted: (_) => controller.sendResetEmail(),
            ),
            const SizedBox(height: 24),

            // ── Send Button ───────────────────────────
            Obx(
              () => CustomButton(
                label: 'Send Reset Email',
                isLoading: controller.isLoading.value,
                onPressed: controller.sendResetEmail,
              ),
            ),
            const SizedBox(height: 32),

            // ── Remember password link ─────────────────
            TextButton(
              onPressed: () => Get.offNamed(Routes.LOGIN),
              child: Text.rich(
                TextSpan(
                  text: 'Remember your password? ',
                  style: TextStyle(color: AppTheme.greyColor, fontSize: 14),
                  children: [
                    TextSpan(
                      text: 'Sign In',
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Divider ───────────────────────────────
            Divider(color: AppTheme.dividerColor),

            // ── Sign Up link ──────────────────────────
            TextButton(
              onPressed: () => Get.offNamed(Routes.REGISTER),
              child: Text.rich(
                TextSpan(
                  text: "Don't have an account? ",
                  style: TextStyle(color: AppTheme.greyColor, fontSize: 14),
                  children: [
                    TextSpan(
                      text: 'Sign Up',
                      style: TextStyle(color: AppTheme.textColor, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
