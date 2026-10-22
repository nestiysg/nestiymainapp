import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../auth/services/auth_service.dart';

class DeleteAccountController extends GetxController {
  final _authService = Get.find<AuthService>();

  final formKey = GlobalKey<FormState>();
  final passwordController = TextEditingController();
  final email = ''.obs;
  final displayName = 'User'.obs;
  final isLoadingProfile = true.obs;
  final isDeleting = false.obs;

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
      final user = _authService.user.value;
      email.value = user?.email ?? '';
      displayName.value = user?.displayName ?? 'User';
    } finally {
      isLoadingProfile.value = false;
    }
  }

  // Accounts that sign in with Google or Apple may have no password;
  // nestiy.com says when one is needed.
  String? validatePassword(String? value) => null;

  Future<void> deleteAccount() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!formKey.currentState!.validate()) return;

    isDeleting.value = true;
    try {
      await _authService.deleteAccount(password: passwordController.text.trim());

      customSnackBar(
        text: 'Your account has been deleted successfully.',
        type: SnackBarType.success,
      );
      Get.offAllNamed(Routes.LOGIN);
    } on ApiException catch (e) {
      customSnackBar(text: e.message, type: SnackBarType.error);
    } catch (_) {
      customSnackBar(
        text: 'Unable to delete your account. Please try again.',
        type: SnackBarType.error,
      );
    } finally {
      isDeleting.value = false;
    }
  }
}
