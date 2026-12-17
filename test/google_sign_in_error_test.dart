// Google sign-in errors show Google's code (10 = the app's fingerprint isn't registered).

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nestiy_mobile_app/modules/auth/controllers/login_controller.dart';

void main() {
  test("Google's code is in the message", () {
    expect(googleSignInError(PlatformException(code: 'sign_in_failed', message: 'c2: 10: ')), 'Google sign-in failed (code 10). Please try again.');
    expect(googleSignInError(PlatformException(code: 'sign_in_failed', message: 'com.google.android.gms.common.api.ApiException: 7: ')), 'Google sign-in failed (code 7). Please try again.');
    expect(googleSignInError(Exception('x')), 'Google sign-in failed. Please try again.');
  });
}
