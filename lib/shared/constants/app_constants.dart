import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class AppConstants {
  // API Configuration
  static const String baseUrl = 'https://api.example.com/v1';
  static const int apiTimeout = 30;

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String itemsCollection = 'items';
  static const String groupsCollection = 'groups';

  // Local Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';

  // App Configuration
  static const String appName = 'Nestiy';
  static const String appVersion = '1.0.0';

  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 8.0;

  static double get bottomPadding {
    return MediaQuery.paddingOf(Get.context!).bottom == 0
        ? 20
        : MediaQuery.paddingOf(Get.context!).bottom + 10;
  }
}
