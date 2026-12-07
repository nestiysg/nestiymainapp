// lib/modules/home/home_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shared/widgets/glass_background.dart';
import '../../theme/app_theme.dart';
import '../../shared/widgets/glass_tab_bar.dart';
import '../dashboard/pages/dashboard_page.dart';
import '../groups/pages/groups_page.dart';
import '../settings/pages/settings_page.dart';
import '../scan/bindings/scan_binding.dart';
import '../scan/pages/scan_page.dart';
import 'controllers/nav_controller.dart';

class HomePage extends GetView<NavController> {
  const HomePage({super.key});

  // Users are managed on the nestiy.com admin page, so there is no admin tab.
  static const _navItems = [
    _NavItem(label: 'Dashboard', assetPath: 'assets/images/home.svg'),
    _NavItem(label: 'Groups', assetPath: 'assets/images/groups.svg'),
    _NavItem(label: 'Scan', assetPath: 'assets/images/qr.svg'),
    _NavItem(label: 'Settings', assetPath: 'assets/images/settings.svg'),
  ];

  Widget _buildTabPage(int index) {
    switch (index) {
      case 0:
        return const DashboardPage();
      case 1:
        return const GroupsPage();
      case 2:
        return const ScanPage();
      case 3:
        return const SettingsPage();
      default:
        return const DashboardPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      const navItems = _navItems;
      final selectedIndex = controller.currentIndex.value
          .clamp(0, navItems.length - 1)
          .toInt();

      // Glass theme (Dec 2026): the calm glass background behind every tab, and the floating
      // frosted tab bar with the content scrolling behind it.
      return Scaffold(
        extendBody: true,
        backgroundColor: AppTheme.backgroundColor,
        body: GlassBackground(
          child: KeyedSubtree(
            key: ValueKey(selectedIndex),
            child: _buildTabPage(selectedIndex),
          ),
        ),
        bottomNavigationBar: GlassTabBar(
          tabs: [
            for (final item in navItems)
              GlassTab(label: item.label, assetPath: item.assetPath),
          ],
          selected: selectedIndex,
          onSelect: (index) {
            if (index == 2) {
              Get.to(() => const ScanPage(), binding: ScanBinding());
              return;
            }
            controller.changePage(index);
          },
        ),
      );
    });
  }
}

class _NavItem {
  const _NavItem({required this.label, required this.assetPath});

  final String label;
  final String assetPath;
}
