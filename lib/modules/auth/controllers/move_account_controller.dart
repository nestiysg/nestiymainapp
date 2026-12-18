// lib/modules/auth/controllers/move_account_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../routes/app_routes.dart';
import '../services/auth_service.dart';

enum MoveStep { working, needsProof, problem }

/// Version 2.0's one-time move: someone still signed in from version 1 (Firebase)
/// is signed in to nestiy.com with the same account and their latest data.
class MoveAccountController extends GetxController {
  final AuthService _auth = Get.find<AuthService>();

  final step = MoveStep.working.obs;
  final isBusy = false.obs;
  final message = ''.obs;

  /// The nestiy.com account's email, when joining needs proof.
  final email = ''.obs;
  final emailSent = false.obs;

  final passwordController = TextEditingController();
  final codeController = TextEditingController();

  @override
  void onReady() {
    super.onReady();
    start();
  }

  @override
  void onClose() {
    passwordController.dispose();
    codeController.dispose();
    super.onClose();
  }

  Future<void> start() => _run();

  Future<void> confirmWithPassword() async {
    if (passwordController.text.isEmpty) {
      message.value = 'Please enter the password of your nestiy.com account.';
      return;
    }
    await _run(password: passwordController.text);
  }

  Future<void> confirmWithCode() async {
    final code = codeController.text.replaceAll(RegExp(r'\D'), '');
    if (code.length != 6) {
      message.value = 'Please enter the 6-digit code from the email.';
      return;
    }
    await _run(code: code);
  }

  /// Asks the server again without a password or code, which emails a new code.
  Future<void> sendCode() => _run(resendOnly: true);

  /// Leaves the move and goes to the normal sign-in.
  Future<void> signInInstead() async {
    await _auth.dropOldFirebaseSignIn();
    Get.offAllNamed(Routes.LOGIN);
  }

  Future<void> _run({String? password, String? code, bool resendOnly = false}) async {
    if (isBusy.value) return;
    isBusy.value = true;
    if (!resendOnly) message.value = '';
    try {
      final result = await _auth.handOffFromFirebase(password: password, code: code);
      switch (result) {
        case HandoffResult.signedIn:
          Get.offAllNamed(Routes.HOME);
        case HandoffResult.needsProof:
          final info = _auth.lastHandoffInfo ?? const {};
          email.value = (info['email'] as String?) ?? '';
          if (resendOnly || (password == null && code == null)) emailSent.value = info['emailSent'] == true;
          if (password != null || code != null) message.value = (info['error'] as String?) ?? 'That password or code is not right.';
          if (resendOnly && emailSent.value) message.value = 'We sent a new code to ${email.value}.';
          step.value = MoveStep.needsProof;
        case HandoffResult.none:
          Get.offAllNamed(Routes.LOGIN);
        case HandoffResult.failed:
          step.value = MoveStep.problem;
      }
    } on ApiException catch (e) {
      message.value = e.message;
      if (e.status == 401 && !_auth.hasOldFirebaseSignIn) {
        Get.offAllNamed(Routes.LOGIN);
        return;
      }
      if (step.value != MoveStep.needsProof) step.value = MoveStep.problem;
    } catch (_) {
      message.value = 'Something went wrong. Please try again.';
      if (step.value != MoveStep.needsProof) step.value = MoveStep.problem;
    } finally {
      isBusy.value = false;
    }
  }
}
