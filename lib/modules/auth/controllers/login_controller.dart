// lib/modules/auth/controllers/login_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../api/api_client.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../services/auth_service.dart';

class LoginController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  // ── Form ─────────────────────────────────────────────────
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // ── Focus nodes ──────────────────────────────────────────
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();

  // ── State ────────────────────────────────────────────────
  final isLoading = false.obs;
  final isGoogleLoading = false.obs;
  final isAppleLoading = false.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    super.onClose();
  }

  // ── Validators ───────────────────────────────────────────
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    return null;
  }

  // ── Submit ───────────────────────────────────────────────
  Future<void> login() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      await _authService.login(emailController.text.trim(), passwordController.text);
      Get.offAllNamed(Routes.HOME);
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Google Sign-In ───────────────────────────────────────
  Future<void> signInWithGoogle() async {
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      isGoogleLoading.value = true;
      // false = the person closed the Google picker: stay silent.
      if (await _authService.signInWithGoogle()) Get.offAllNamed(Routes.HOME);
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Google sign-in failed. Please try again.');
    } finally {
      isGoogleLoading.value = false;
    }
  }

  // ── Apple Sign-In ────────────────────────────────────────
  Future<void> signInWithApple() async {
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      isAppleLoading.value = true;
      // false = the person closed the Apple sheet: stay silent.
      if (await _authService.signInWithApple()) Get.offAllNamed(Routes.HOME);
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Apple sign-in failed. Please try again.');
    } finally {
      isAppleLoading.value = false;
    }
  }

  // ── Helpers ──────────────────────────────────────────────
  void _showError(String message) {
    customSnackBar(text: message, type: SnackBarType.error);
  }
}
