import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/app_theme.dart';
import 'storage_service.dart';

/// Light, dark or the phone's setting (the default). Saved on the phone.
class ThemeService extends GetxService with WidgetsBindingObserver {
  static const _key = 'theme_mode';

  final mode = ThemeMode.system.obs;

  StorageService get _storage => Get.find<StorageService>();

  ThemeService init() {
    final saved = _storage.getString(_key);
    mode.value = ThemeMode.values.firstWhere((m) => m.name == saved, orElse: () => ThemeMode.system);
    AppTheme.isDark = _resolveDark();
    WidgetsBinding.instance.addObserver(this);
    return this;
  }

  bool _resolveDark() => switch (mode.value) {
    ThemeMode.dark => true,
    ThemeMode.light => false,
    ThemeMode.system => WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark,
  };

  Future<void> setMode(ThemeMode value) async {
    mode.value = value;
    await _storage.setString(_key, value.name);
    Get.changeThemeMode(value);
    _apply();
  }

  // The phone switched between light and dark.
  @override
  void didChangePlatformBrightness() {
    if (mode.value == ThemeMode.system) _apply();
  }

  // AppTheme's colours are read while building, so every screen is rebuilt
  // (keeping its state) when the theme changes.
  void _apply() {
    final dark = _resolveDark();
    if (dark == AppTheme.isDark) return;
    AppTheme.isDark = dark;
    WidgetsBinding.instance.addPostFrameCallback((_) => Get.forceAppUpdate());
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
