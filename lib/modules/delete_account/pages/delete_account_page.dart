import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_textfield.dart';
import '../../../theme/theme.dart';
import '../controllers/delete_account_controller.dart';
import '../widgets/delete_account_warning_card.dart';
import '../../../shared/widgets/glass_background.dart';

class DeleteAccountPage extends GetView<DeleteAccountController> {
  const DeleteAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Delete Account',
        leadingIcon: Icons.arrow_back_rounded,
        leadingOnTap: () => Get.back(),
      ),
      body: GlassBackground(child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.defaultPadding,
          vertical: 20,
        ),
        child: Form(
          key: controller.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.errorColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_forever_rounded,
                  size: 36,
                  color: AppTheme.errorColor,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Delete your account?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter your password to confirm. Your Nestiy account and everything saved in it will be deleted, on the website too. '
                'If you sign in with Google or Apple, you can leave the password empty.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: AppTheme.greyColor,
                ),
              ),
              const SizedBox(height: 24),
              const DeleteAccountWarningCard(),
              const SizedBox(height: 24),
              Obx(() {
                if (controller.isLoadingProfile.value) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  );
                }

                return Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Signed in as ${controller.email.value}',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.greyColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      headerText: 'Password',
                      hint: 'Enter your password',
                      controller: controller.passwordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      prefixIcon: Icon(
                        Icons.lock_outline_rounded,
                        color: AppTheme.greyTint1,
                      ),
                      validator: controller.validatePassword,
                      onFieldSubmitted: (_) => controller.deleteAccount(),
                    ),
                    const SizedBox(height: 24),
                    Obx(
                      () => CustomButton(
                        onPressed: controller.isDeleting.value
                            ? null
                            : controller.deleteAccount,
                        isLoading: controller.isDeleting.value,
                        isDisabled: controller.isDeleting.value,
                        label: 'Delete Account',
                        prefixIcon: const Icon(
                          Icons.delete_forever_outlined,
                          size: 20,
                        ),
                        backgroundColor: AppTheme.errorColor,
                        foregroundColor: Colors.white,
                        borderColor: AppTheme.errorColor,
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      )),
    );
  }
}
