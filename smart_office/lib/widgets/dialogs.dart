import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/config.dart';
import '../app/theme.dart';
import '../models/user.dart';

import 'package:url_launcher/url_launcher.dart';

void showMessage(String message, {bool error = false}) {
  final ctx = Get.context;
  if (ctx == null) return;
  ScaffoldMessenger.of(ctx)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), backgroundColor: error ? AppColors.danger : AppColors.deep, behavior: SnackBarBehavior.floating));
}

Future<bool> confirmDialog(String title, String message, {String confirm = 'Delete', bool danger = true}) async {
  final ok = await Get.dialog<bool>(
    AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Get.back(result: true),
          style: TextButton.styleFrom(foregroundColor: danger ? AppColors.danger : AppColors.green),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return ok == true;
}

Future<String?> textInputDialog(String title, {String initial = '', String label = 'Name', String action = 'Save', int maxLength = 120}) async {
  final ctrl = TextEditingController(text: initial);
  final result = await Get.dialog<String>(
    AlertDialog(
      title: Text(title),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        maxLength: maxLength,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: label),
        onSubmitted: (v) => Get.back(result: v.trim()),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Get.back(result: ctrl.text.trim()),
          child: Text(action),
        ),
      ],
    ),
  );
  return result;
}

/// Explains a plan limit. Plans are bought on the website, never in the app;
/// the "manage" link only shows when [AppConfig.showWebUpgradeLink] is on.
Future<void> showPlanLimit(String message, Plan plan) {
  return Get.dialog(
    AlertDialog(
      icon: const Icon(Icons.workspace_premium_outlined, color: AppColors.amber, size: 32),
      title: Text('${plan.name} plan limit'),
      content: Text(
        AppConfig.showWebUpgradeLink
            ? '$message\n\nYou can change your plan in Smart Office on the Nestiy website, then use the same account here.'
            : message,
      ),
      actions: [
        if (AppConfig.showWebUpgradeLink)
          TextButton(
            onPressed: () {
              Get.back();
              launchUrl(Uri.parse(AppConfig.webOfficeUrl), mode: LaunchMode.externalApplication);
            },
            child: const Text('Open website'),
          ),
        TextButton(onPressed: () => Get.back(), child: const Text('OK')),
      ],
    ),
  );
}

/// A bottom sheet of choices (ListTiles), on a Material surface so taps show.
Future<T?> optionSheet<T>(List<Widget> children) {
  return Get.bottomSheet<T>(
    SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    ),
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
  );
}

class BusyOverlay {
  static Future<T> run<T>(Future<T> Function() task, {String label = 'Please wait…'}) async {
    Get.dialog(
      PopScope(
        canPop: false,
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
                  const SizedBox(width: 16),
                  Text(label, style: const TextStyle(fontSize: 15)),
                ],
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
    try {
      return await task();
    } finally {
      if (Get.isDialogOpen == true) Get.back();
    }
  }
}
