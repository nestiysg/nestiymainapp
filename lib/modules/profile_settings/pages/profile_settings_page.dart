import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_textfield.dart';
import '../../../theme/app_theme.dart';
import '../controllers/profile_settings_controller.dart';
import '../../../shared/widgets/glass_background.dart';

class ProfileSettingsPage extends GetView<ProfileSettingsController> {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Profile',
        leadingIcon: Icons.arrow_back,
        leadingOnTap: () => Get.back(),
      ),
      body: GlassBackground(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CustomTextField(
              headerText: 'Name',
              controller: controller.nameController,
              hint: 'Enter your name',
              prefixIcon: Icon(
                Icons.person_outline_rounded,
                color: AppTheme.greyTint1,
              ),
              validator: controller.validateName,
            ),
            const SizedBox(height: 18),
            CustomTextField(
              headerText: 'Email',
              controller: controller.emailController,
              enabled: false,
              prefixIcon: Icon(
                Icons.mail_outline_rounded,
                color: AppTheme.greyTint1,
              ),
            ),
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Country',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 8),
            Obx(() {
              final code = controller.selectedCountryCode.value;
              final country = code == null ? null : Country.parse(code);

              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => showCountryPicker(
                  context: context,
                  onSelect: (picked) =>
                      controller.selectCountry(picked.countryCode),
                ),
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.dividerColor),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.public_outlined, color: AppTheme.greyTint1),
                      const SizedBox(width: 12),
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
            const SizedBox(height: 18),
            CustomTextField(
              headerText: 'New Password',
              controller: controller.newPasswordController,
              hint: 'Enter new password',
              obscureText: true,
              prefixIcon: Icon(
                Icons.lock_outline_rounded,
                color: AppTheme.greyTint1,
              ),
              validator: controller.validateNewPassword,
            ),
            const SizedBox(height: 18),
            CustomTextField(
              headerText: 'Confirm Password',
              controller: controller.confirmPasswordController,
              hint: 'Re-enter new password',
              obscureText: true,
              prefixIcon: Icon(
                Icons.lock_reset_outlined,
                color: AppTheme.greyTint1,
              ),
              validator: controller.validateConfirmPassword,
            ),
            const SizedBox(height: 32),
            Obx(
              () => CustomButton(
                onPressed: controller.isUpdating.value
                    ? null
                    : controller.updateProfile,
                isLoading: controller.isUpdating.value,
                isDisabled: controller.isUpdating.value,
                label: 'Update Profile',
                prefixIcon: const Icon(Icons.badge_outlined, size: 20),
              ),
            ),
          ],
        ),
      )),
    );
  }
}
