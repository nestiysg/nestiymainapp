// lib/modules/home/home_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../theme/theme.dart';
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
    _NavItem(label: 'Grocery', assetPath: 'assets/images/groups.svg'),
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

      return Scaffold(
        body: KeyedSubtree(
          key: ValueKey(selectedIndex),
          child: _buildTabPage(selectedIndex),
        ),
        // A thin line above the tabs instead of a shadow.
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: AppTheme.dividerColor.withValues(alpha: 0.7),
              ),
            ),
          ),
          child: BottomNavigationBar(
            elevation: 0,
            currentIndex: selectedIndex,
            onTap: (index) {
              if (index == 2) {
                Get.to(() => const ScanPage(), binding: ScanBinding());
                return;
              }

              controller.changePage(index);
            },
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppTheme.primaryColor,
            unselectedItemColor: AppTheme.greyColor,
            selectedLabelStyle: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            items: navItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  item.assetPath,
                  width: 22,
                  height: 22,
                  colorFilter: ColorFilter.mode(
                    selectedIndex == index
                        ? AppTheme.primaryColor
                        : AppTheme.greyColor,
                    BlendMode.srcIn,
                  ),
                ),
                label: item.label,
              );
            }).toList(),
          ),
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
