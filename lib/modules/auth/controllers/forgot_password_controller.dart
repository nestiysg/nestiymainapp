// lib/modules/auth/controllers/forgot_password_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../api/api_client.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../services/auth_service.dart';

class ForgotPasswordController extends GetxController {
  // ── Form ─────────────────────────────────────────────────
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final emailFocus = FocusNode();

  // ── State ────────────────────────────────────────────────
  final isLoading = false.obs;

  @override
  void onClose() {
    emailController.dispose();
    emailFocus.dispose();
    super.onClose();
  }

  // ── Validator ─────────────────────────────────────────────
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  // ── Submit ────────────────────────────────────────────────
  Future<void> sendResetEmail() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;

      // nestiy.com emails a link that opens the website to choose a new password.
      final message = await Get.find<AuthService>().forgotPassword(emailController.text.trim());

      Get.back();
      customSnackBar(text: message, type: SnackBarType.success);
    } on ApiException catch (e) {
      customSnackBar(text: e.message, type: SnackBarType.error);
    } catch (_) {
      customSnackBar(
        text: 'Something went wrong. Please try again.',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
