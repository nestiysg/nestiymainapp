// lib/modules/auth/pages/login_page.dart

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../theme/theme.dart';
import '../../../routes/app_routes.dart';
import '../controllers/login_controller.dart';
import 'widgets/apple_sign_in_button.dart';
import 'widgets/google_sign_in_button.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Container(
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withValues(alpha: 0.05),
                AppTheme.white,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
            ),
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 32,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // ── Logo, with Nestiy waving beside it ───
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset('assets/images/logo.svg', height: 64),
                            const SizedBox(width: 8),
                            const NestiyImage(NestiyPose.hello, size: 76, float: true),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // ── Heading ───────────────────────────────
                        Text(
                          'Welcome to Nestiy',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sign in to your account to continue',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.greyColor,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // ── Email ─────────────────────────────────
                        CustomTextField(
                          headerText: 'Email',
                          hint: 'Enter your email',
                          controller: controller.emailController,
                          focusNode: controller.emailFocus,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          prefixIcon: Icon(
                            Icons.email_outlined,
                            color: AppTheme.greyTint1,
                          ),
                          validator: controller.validateEmail,
                          onFieldSubmitted: (_) => FocusScope.of(
                            context,
                          ).requestFocus(controller.passwordFocus),
                        ),
                        const SizedBox(height: 16),

                        // ── Password ──────────────────────────────
                        CustomTextField(
                          headerText: 'Password',
                          hint: 'Enter your password',
                          controller: controller.passwordController,
                          focusNode: controller.passwordFocus,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          prefixIcon: Icon(
                            Icons.lock_outline_rounded,
                            color: AppTheme.greyTint1,
                          ),
                          validator: controller.validatePassword,
                          onFieldSubmitted: (_) => controller.login(),
                        ),
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: () => Get.toNamed(Routes.FORGOT_PASSWORD),
                            borderRadius: BorderRadius.circular(4),
                            child: Text(
                              'Forgot Password?',
                              style: TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // ── Sign In Button ────────────────────────
                        Obx(
                          () => CustomButton(
                            label: 'Sign In',
                            isLoading: controller.isLoading.value,
                            onPressed: controller.login,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Divider ───────────────────────────────
                        const OrDivider(),
                        const SizedBox(height: 24),

                        // ── Google Sign-In ────────────────────────
                        Obx(
                          () => GoogleSignInButton(
                            isLoading: controller.isGoogleLoading.value,
                            onPressed: controller.signInWithGoogle,
                          ),
                        ),

                        // ── Apple Sign-In (iOS only) ──────────────
                        if (!kIsWeb && Platform.isIOS) ...[
                          const SizedBox(height: 12),
                          Obx(
                            () => AppleSignInButton(
                              isLoading: controller.isAppleLoading.value,
                              onPressed: controller.signInWithApple,
                            ),
                          ),
                        ],
                        const SizedBox(height: 32),

                        // ── Sign Up Link ──────────────────────────
                        Center(
                          child: TextButton(
                            onPressed: () => Get.offNamed(Routes.REGISTER),
                            child: RichText(
                              text: TextSpan(
                                text: 'Don\'t have an account? ',
                                style: TextStyle(
                                  color: AppTheme.greyColor,
                                  fontSize: 14,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Sign Up',
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
