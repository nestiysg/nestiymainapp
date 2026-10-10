import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/theme.dart';
import '../constants/app_constants.dart';

enum SnackBarType { success, error, info }

customSnackBar({
  required String text,
  SnackBarType type = SnackBarType.success,
}) {
  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }
  return Get.rawSnackbar(
    message: text,
    backgroundColor: SnackBarType.success == type
        ? AppTheme.primaryColor.withValues(alpha: 0.8)
        : SnackBarType.error == type
        ? AppTheme.errorColor.withValues(alpha: 0.8)
        : AppTheme.infoColor.withValues(alpha: 0.9),
    messageText: Text(
      text,
      style: ThemeData().textTheme.bodyMedium?.copyWith(color: AppTheme.white),
    ),
    snackPosition: SnackPosition.TOP,
    margin: EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
    borderRadius: AppConstants.defaultBorderRadius,
  );
}
