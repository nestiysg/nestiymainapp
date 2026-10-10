// lib/modules/auth/controllers/sign_up_controller.dart

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nestiy_mobile_app/shared/widgets/custom_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../services/auth_service.dart';

class SignUpController extends GetxController {
  final AuthService _authService = AuthService();

  // ── Form ─────────────────────────────────────────────────
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // ── Focus nodes ──────────────────────────────────────────
  final nameFocus = FocusNode();
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final confirmPasswordFocus = FocusNode();

  // ── State ────────────────────────────────────────────────
  final isLoading = false.obs;
  final selectedCountryCode = RxnString();
  final isCountryError = false.obs;

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nameFocus.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    confirmPasswordFocus.dispose();
    super.onClose();
  }

  // ── Validators ───────────────────────────────────────────
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    if (value.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != passwordController.text) return 'Passwords do not match';
    return null;
  }

  void selectCountry(String countryCode) {
    selectedCountryCode.value = countryCode;
    isCountryError.value = false;
  }

  // ── Submit ───────────────────────────────────────────────
  Future<void> signUp() async {
    // Dismiss keyboard
    FocusManager.instance.primaryFocus?.unfocus();

    if (selectedCountryCode.value == null) {
      isCountryError.value = true;
    }

    if (!formKey.currentState!.validate() || selectedCountryCode.value == null) {
      return;
    }

    try {
      isLoading.value = true;

      await _authService.signUp(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        country: selectedCountryCode.value!,
      );

      Get.offAllNamed(Routes.HOME);
    } on FirebaseException catch (e) {
      _showError(_mapFirebaseError(e.code));
    } catch (_) {
      _showError('Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Helpers ──────────────────────────────────────────────
  void _showError(String message) {
    customSnackBar(text: message, type: SnackBarType.error);
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'operation-not-allowed':
        return 'Email sign-up is currently disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Sign up failed. Please try again.';
    }
  }
}
