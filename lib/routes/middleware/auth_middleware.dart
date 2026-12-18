// lib/routes/middleware/auth_middleware.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../modules/auth/services/auth_service.dart';
import '../app_routes.dart';

/// Blocks unauthenticated users.
/// Apply to protected routes (e.g. /home).
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthService>();
    if (!auth.signedIn) {
      // Updated from version 1 while signed in there: move the account to nestiy.com once.
      if (auth.hasOldFirebaseSignIn) return const RouteSettings(name: Routes.MOVE_ACCOUNT);
      return const RouteSettings(name: Routes.LOGIN);
    }

    return null; // signed in — allow
  }
}
