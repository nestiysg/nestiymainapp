import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../auth/services/auth_service.dart';

class DeleteAccountController extends GetxController {
  final _auth = FirebaseAuth.instance;
  final _authService = AuthService();

  final formKey = GlobalKey<FormState>();
  final passwordController = TextEditingController();
  final email = ''.obs;
  final displayName = 'User'.obs;
  final isLoadingProfile = true.obs;
  final isDeleting = false.obs;

  User? get _currentUser => _auth.currentUser;

  @override
  void onInit() {
    super.onInit();
    _loadUser();
  }

  @override
  void onClose() {
    passwordController.dispose();
    super.onClose();
  }

  Future<void> _loadUser() async {
    isLoadingProfile.value = true;
    try {
      final user = _currentUser;
      if (user == null) {
        email.value = '';
        displayName.value = 'User';
        return;
      }

      email.value = user.email ?? '';
      displayName.value = (user.displayName?.trim().isNotEmpty ?? false)
          ? user.displayName!.trim()
          : 'User';
    } finally {
      isLoadingProfile.value = false;
    }
  }

  String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Password is required';
    }
    return null;
  }

  Future<void> deleteAccount() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!formKey.currentState!.validate()) return;

    final user = _currentUser;
    final userEmail = user?.email;
    if (user == null || userEmail == null) {
      customSnackBar(
        text: 'Please login again to continue.',
        type: SnackBarType.error,
      );
      return;
    }

    isDeleting.value = true;
    try {
      final credential = EmailAuthProvider.credential(
        email: userEmail,
        password: passwordController.text.trim(),
      );

      await user.reauthenticateWithCredential(credential);
      await user.delete();
      await _authService.signOut();

      customSnackBar(
        text: 'Your account has been deleted successfully.',
        type: SnackBarType.success,
      );
      Get.offAllNamed(Routes.LOGIN);
    } on FirebaseAuthException catch (e) {
      customSnackBar(text: _mapFirebaseError(e.code), type: SnackBarType.error);
    } catch (_) {
      customSnackBar(
        text: 'Unable to delete your account. Please try again.',
        type: SnackBarType.error,
      );
    } finally {
      isDeleting.value = false;
    }
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect password. Please try again.';
      case 'requires-recent-login':
        return 'Please login again to delete your account.';
      case 'user-disabled':
        return 'This account has been disabled.';
      default:
        return 'Unable to delete your account. Please try again.';
    }
  }
}
