// lib/modules/auth/pages/register_page.dart

import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:country_picker/country_picker.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nestiy_mobile_app/routes/app_routes.dart';
import 'package:nestiy_mobile_app/shared/constants/app_constants.dart';
import 'package:nestiy_mobile_app/theme/theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../controllers/login_controller.dart';
import '../controllers/sign_up_controller.dart';
import 'widgets/apple_sign_in_button.dart';
import 'widgets/google_sign_in_button.dart';
import '../../../shared/widgets/glass_background.dart';

class RegisterPage extends GetView<SignUpController> {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: GlassBackground(child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
              vertical: 32,
            ),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ── Heading ──────────────────────────────
                  const Text(
                    'Welcome to My Grocery',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Create an account to start managing your stock',
                    style: TextStyle(fontSize: 16, color: AppTheme.greyColor),
                  ),
                  const SizedBox(height: 32),

                  // ── Full Name ─────────────────────────────
                  CustomTextField(
                    headerText: 'Name',
                    hint: 'Full Name',
                    controller: controller.nameController,
                    focusNode: controller.nameFocus,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    validator: controller.validateName,
                    onFieldSubmitted: (_) => FocusScope.of(
                      context,
                    ).requestFocus(controller.emailFocus),
                  ),
                  const SizedBox(height: 16),

                  // ── Email ─────────────────────────────────
                  CustomTextField(
                    headerText: 'Email',
                    hint: 'Enter your email',
                    controller: controller.emailController,
                    focusNode: controller.emailFocus,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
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
                    textInputAction: TextInputAction.next,
                    validator: controller.validatePassword,
                    onFieldSubmitted: (_) => FocusScope.of(
                      context,
                    ).requestFocus(controller.confirmPasswordFocus),
                  ),
                  const SizedBox(height: 16),

                  // ── Confirm Password ──────────────────────
                  CustomTextField(
                    headerText: 'Confirm Password',
                    hint: 'Confirm your password',
                    controller: controller.confirmPasswordController,
                    focusNode: controller.confirmPasswordFocus,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    validator: controller.validateConfirmPassword,
                    onFieldSubmitted: (_) => controller.signUp(),
                  ),
                  const SizedBox(height: 16),

                  // ── Country ────────────────────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Country',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    final code = controller.selectedCountryCode.value;
                    final country = code == null ? null : Country.parse(code);
                    final hasError = controller.isCountryError.value;

                    return InkWell(
                      borderRadius: BorderRadius.circular(
                        AppConstants.defaultBorderRadius,
                      ),
                      onTap: () => showCountryPicker(
                        context: context,
                        onSelect: (picked) =>
                            controller.selectCountry(picked.countryCode),
                      ),
                      child: Container(
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppConstants.defaultBorderRadius,
                          ),
                          border: Border.all(
                            color: hasError
                                ? Theme.of(context).colorScheme.error
                                : AppTheme.dividerColor,
                          ),
                        ),
                        child: Row(
                          children: [
                            if (country != null) ...[
                              Text(
                                country.flagEmoji,
                                style: const TextStyle(fontSize: 20),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: Text(
                                country?.name ?? 'Select your country',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: country == null
                                      ? AppTheme.greyColor
                                      : AppTheme.textColor,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppTheme.greyColor,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  Obx(
                    () => controller.isCountryError.value
                        ? Padding(
                            padding: const EdgeInsets.only(top: 6, left: 4),
                            child: Text(
                              'Please select your country',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 12),
                  // ── Privacy Policy Consent ────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      alignment: WrapAlignment.start,
                      crossAxisAlignment: WrapCrossAlignment.start,
                      children: [
                        Text(
                          'By creating an account, you agree to our ',
                          style: TextStyle(
                            color: AppTheme.greyColor,
                            fontSize: 13,
                          ),
                        ),
                        InkWell(
                          onTap: () async {
                            const privacyUrl =
                                'https://www.nestiy.com/privacy-policy.html';

                            if (!kIsWeb &&
                                defaultTargetPlatform ==
                                    TargetPlatform.android) {
                              final launched = await launchUrl(
                                Uri.parse(privacyUrl),
                                mode: LaunchMode.externalApplication,
                              );

                              if (!launched) {
                                Get.snackbar(
                                  'Error',
                                  'Unable to open Privacy Policy.',
                                );
                              }
                              return;
                            }

                            await Get.toNamed(
                              Routes.WEB_PAGE,
                              arguments: {
                                'title': 'Privacy Policy',
                                'url': privacyUrl,
                              },
                            );
                          },
                          borderRadius: BorderRadius.circular(4),
                          child: Text(
                            'Privacy Policy',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: Theme.of(
                                context,
                              ).colorScheme.primary,
                            ),
                          ),
                        ),
                        Text(
                          '.',
                          style: TextStyle(
                            color: AppTheme.greyColor,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── Create Account Button ─────────────────
                  Obx(
                    () => CustomButton(
                      label: 'Create Account',
                      isLoading: controller.isLoading.value,
                      onPressed: controller.signUp,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Divider ───────────────────────────────
                  const OrDivider(),
                  const SizedBox(height: 24),

                  // ── Google Sign-In ────────────────────────
                  // Re-uses LoginController so the link-existing-account
                  // flow is identical to the login page.
                  Builder(
                    builder: (context) {
                      final loginController = Get.find<LoginController>();
                      return Column(
                        children: [
                          Obx(
                            () => GoogleSignInButton(
                              label: 'Sign up with Google',
                              isLoading: loginController.isGoogleLoading.value,
                              onPressed: loginController.signInWithGoogle,
                            ),
                          ),
                          if (!kIsWeb && Platform.isIOS) ...[
                            const SizedBox(height: 12),
                            Obx(
                              () => AppleSignInButton(
                                label: 'Sign up with Apple',
                                isLoading: loginController.isAppleLoading.value,
                                onPressed: loginController.signInWithApple,
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // ── Sign In Link ──────────────────────────
                  Center(
                    child: TextButton(
                      onPressed: () => Get.offNamed(Routes.LOGIN),
                      child: Text.rich(
                        TextSpan(
                          text: 'Already have an account? ',
                          style: TextStyle(
                            color: AppTheme.greyColor,
                            fontSize: 14,
                          ),
                          children: [
                            TextSpan(
                              text: 'Sign In',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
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
        )),
      ),
    );
  }
}
