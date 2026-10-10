// lib/modules/auth/controllers/forgot_password_controller.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../shared/widgets/custom_snackbar.dart';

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

      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: emailController.text.trim(),
      );

      Get.back();

      customSnackBar(
        text:
            'Password reset email sent. Please check your inbox and spam folder.',
        type: SnackBarType.success,
      );
    } on FirebaseAuthException catch (e) {
      customSnackBar(text: _mapFirebaseError(e.code), type: SnackBarType.error);
    } catch (_) {
      customSnackBar(
        text: 'Something went wrong. Please try again.',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ── Helpers ───────────────────────────────────────────────
  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-email':
        return 'No account found with this email address.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Failed to send reset email. Please try again.';
    }
  }
}
