// lib/routes/middleware/auth_middleware.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app_routes.dart';

/// Blocks unauthenticated users.
/// Apply to protected routes (e.g. /home).
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final isSignedIn = FirebaseAuth.instance.currentUser != null;

    if (!isSignedIn) {
      return const RouteSettings(name: Routes.LOGIN);
    }

    return null; // signed in — allow
  }
}
