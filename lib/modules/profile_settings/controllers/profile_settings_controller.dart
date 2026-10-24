import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/widgets/custom_textfield.dart';
import '../../auth/services/auth_service.dart';
import '../../../theme/app_theme.dart';

class ProfileSettingsController extends GetxController {
  final _authService = Get.find<AuthService>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isUpdating = false.obs;
  final isSigningOut = false.obs;
  final isReverifying = false.obs;
  final selectedCountryCode = RxnString();

  @override
  void onInit() {
    super.onInit();
    _loadProfile();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  Future<void> _loadProfile() async {
    _show();
    try {
      await _authService.refresh();
      _show();
    } catch (_) {
      // Keep the details already on the phone.
    }
  }

  void _show() {
    final user = _authService.user.value;
    if (user == null) return;
    nameController.text = user.name;
    emailController.text = user.email;
    selectedCountryCode.value = user.country.isEmpty ? null : user.country;
    update();
  }

  void selectCountry(String countryCode) {
    selectedCountryCode.value = countryCode;
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    return null;
  }

  String? validateNewPassword(String? value) {
    if (value == null || value.isEmpty) return null;
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (newPasswordController.text.isEmpty &&
        (value == null || value.isEmpty)) {
      return null;
    }
    if (value != newPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> updateProfile({String? currentPassword}) async {
    final nameError = validateName(nameController.text);
    final newPasswordError = validateNewPassword(newPasswordController.text);
    final confirmPasswordError = validateConfirmPassword(
      confirmPasswordController.text,
    );

    if (nameError != null) {
      customSnackBar(text: nameError, type: SnackBarType.error);
      return;
    }
    if (newPasswordError != null) {
      customSnackBar(text: newPasswordError, type: SnackBarType.error);
      return;
    }
    if (confirmPasswordError != null) {
      customSnackBar(text: confirmPasswordError, type: SnackBarType.error);
      return;
    }

    final user = _authService.user.value;
    if (user == null) {
      customSnackBar(text: 'Please login again.', type: SnackBarType.error);
      return;
    }

    final trimmedName = nameController.text.trim();
    final newPassword = newPasswordController.text.trim();

    // nestiy.com asks for the current password before setting a new one.
    if (newPassword.isNotEmpty && currentPassword == null) {
      _showReverifyDialog(
        message: 'Enter your current password to set a new one.',
        retryProfileUpdate: true,
      );
      return;
    }

    isUpdating.value = true;
    try {
      if (user.name != trimmedName) {
        await _authService.updateName(trimmedName);
      }
      final country = selectedCountryCode.value;
      if (country != null && country != user.country) {
        await _authService.updateCountry(country);
      }

      if (newPassword.isNotEmpty) {
        await _authService.changePassword(currentPassword!, newPassword);
      }

      newPasswordController.clear();
      confirmPasswordController.clear();

      customSnackBar(
        text: 'Profile updated successfully',
        type: SnackBarType.success,
      );
      update();
    } on ApiException catch (e) {
      customSnackBar(text: e.message, type: SnackBarType.error);
    } catch (_) {
      customSnackBar(
        text: 'Failed to update profile',
        type: SnackBarType.error,
      );
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> logout() async {
    isSigningOut.value = true;
    try {
      await _authService.logout();
      Get.offAllNamed(Routes.LOGIN);
    } finally {
      isSigningOut.value = false;
    }
  }

  void _showReverifyDialog({
    required String message,
    bool retryProfileUpdate = false,
  }) {
    var password = '';
    final popupFormKey = GlobalKey<FormState>();

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Icon(
                    Icons.lock_clock_outlined,
                    color: Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Current Password',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.greyColor,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Form(
                  key: popupFormKey,
                  child: CustomTextField(
                    headerText: 'Password',
                    hint: 'Enter your password',
                    obscureText: true,
                    prefixIcon: Icon(
                      Icons.lock_outline_rounded,
                      color: AppTheme.greyTint1,
                    ),
                    onChanged: (value) => password = value,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Password is required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 20),
                CustomButton(
                  onPressed: Get.back,
                  variant: ButtonVariant.secondary,
                  label: 'Cancel',
                ),
                const SizedBox(height: 12),
                Obx(
                  () => CustomButton(
                    onPressed: isReverifying.value
                        ? null
                        : () async {
                            if (!(popupFormKey.currentState?.validate() ??
                                false)) {
                              return;
                            }

                            if (Get.isDialogOpen ?? false) {
                              Get.back();
                            }
                            if (retryProfileUpdate) {
                              await updateProfile(
                                currentPassword: password.trim(),
                              );
                            }
                          },
                    isLoading: isReverifying.value,
                    isDisabled: isReverifying.value,
                    label: 'Continue',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}
