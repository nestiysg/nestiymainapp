import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/widgets/custom_textfield.dart';
import '../../auth/services/auth_service.dart';

class ProfileSettingsController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final _authService = AuthService();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isUpdating = false.obs;
  final isSigningOut = false.obs;
  final isReverifying = false.obs;
  final selectedCountryCode = RxnString();

  User? get _currentUser => FirebaseAuth.instance.currentUser;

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
    final user = _currentUser;
    if (user == null) return;

    nameController.text = user.displayName ?? '';
    emailController.text = user.email ?? '';

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      final data = doc.data();
      if (data == null) return;

      nameController.text = (data['name'] as String?)?.trim().isNotEmpty == true
          ? (data['name'] as String)
          : nameController.text;
      emailController.text =
          (data['email'] as String?)?.trim().isNotEmpty == true
          ? (data['email'] as String)
          : emailController.text;
      selectedCountryCode.value = data['country'] as String?;
      update();
    } catch (_) {
      // Keep auth fallback values when Firestore read fails.
    }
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

  Future<void> updateProfile() async {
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

    final user = _currentUser;
    if (user == null) {
      customSnackBar(text: 'Please login again.', type: SnackBarType.error);
      return;
    }

    final trimmedName = nameController.text.trim();
    final newPassword = newPasswordController.text.trim();

    isUpdating.value = true;
    try {
      final updates = <String, dynamic>{
        'name': trimmedName,
        'updatedAt': FieldValue.serverTimestamp(),
        if (selectedCountryCode.value != null)
          'country': selectedCountryCode.value,
      };

      if (user.displayName != trimmedName) {
        await user.updateDisplayName(trimmedName);
      }

      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(updates, SetOptions(merge: true));

      if (newPassword.isNotEmpty) {
        await user.updatePassword(newPassword);
      }

      newPasswordController.clear();
      confirmPasswordController.clear();

      customSnackBar(
        text: 'Profile updated successfully',
        type: SnackBarType.success,
      );
      update();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        _showReverifyDialog(
          message: 'Please login again to update your password.',
          retryProfileUpdate: true,
        );
      } else {
        customSnackBar(
          text: e.message ?? 'Failed to update profile',
          type: SnackBarType.error,
        );
      }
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
      await _authService.signOut();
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
                  'Re-verify Account',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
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
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      color: Color(0xFF94A3B8),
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

                            final user = _currentUser;
                            final email = user?.email;
                            if (user == null || email == null) {
                              Get.back();
                              customSnackBar(
                                text: 'Please login again.',
                                type: SnackBarType.error,
                              );
                              return;
                            }

                            isReverifying.value = true;
                            try {
                              final credential = EmailAuthProvider.credential(
                                email: email,
                                password: password.trim(),
                              );
                              await user.reauthenticateWithCredential(
                                credential,
                              );

                              if (Get.isDialogOpen ?? false) {
                                Get.back();
                              }

                              customSnackBar(
                                text: 'Verification successful',
                                type: SnackBarType.success,
                              );

                              if (retryProfileUpdate) {
                                await updateProfile();
                              }
                            } on FirebaseAuthException catch (e) {
                              customSnackBar(
                                text: e.code == 'wrong-password'
                                    ? 'Incorrect password'
                                    : (e.message ?? 'Verification failed'),
                                type: SnackBarType.error,
                              );
                            } catch (_) {
                              customSnackBar(
                                text: 'Verification failed',
                                type: SnackBarType.error,
                              );
                            } finally {
                              isReverifying.value = false;
                            }
                          },
                    isLoading: isReverifying.value,
                    isDisabled: isReverifying.value,
                    label: 'Verify',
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
