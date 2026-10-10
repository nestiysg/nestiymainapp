// lib/modules/home/home_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../theme/theme.dart';
import '../dashboard/pages/dashboard_page.dart';
import '../finance/pages/finance_page.dart';
import '../groups/pages/groups_page.dart';
import '../settings/pages/settings_page.dart';
import '../scan/bindings/scan_binding.dart';
import '../scan/pages/scan_page.dart';
import '../user_directory/user_directory_page.dart';
import '../user_directory/user_directory_binding.dart';
import '../user_directory/user_directory_controller.dart';
import 'controllers/nav_controller.dart';

class HomePage extends GetView<NavController> {
  const HomePage({super.key});

  List<_NavItem> getNavItems(bool isAdmin) {
    final items = [
      const _NavItem(label: 'Dashboard', assetPath: 'assets/images/home.svg'),
      const _NavItem(label: 'Grocery', assetPath: 'assets/images/groups.svg'),
      const _NavItem(label: 'Finance', assetPath: 'assets/images/finance.svg'),
      const _NavItem(label: 'Scan', assetPath: 'assets/images/qr.svg'),
      const _NavItem(
        label: 'Settings',
        assetPath: 'assets/images/settings.svg',
      ),
    ];
    if (isAdmin) {
      items.insert(
        4,
        const _NavItem(label: 'Admins', assetPath: 'assets/images/admin.svg'),
      );
    }
    return items;
  }

  Widget _buildTabPage(int index, bool isAdmin) {
    if (isAdmin) {
      switch (index) {
        case 0:
          return const DashboardPage();
        case 1:
          return const GroupsPage();
        case 2:
          return const FinancePage();
        case 3:
          return const ScanPage();
        case 4:
          // Ensure UserDirectoryController is initialized with binding
          UserDirectoryBinding().dependencies();
          return const UserDirectoryPage();
        case 5:
          return const SettingsPage();
        default:
          return const DashboardPage();
      }
    } else {
      switch (index) {
        case 0:
          return const DashboardPage();
        case 1:
          return const GroupsPage();
        case 2:
          return const FinancePage();
        case 3:
          return const ScanPage();
        case 4:
          return const SettingsPage();
        default:
          return const DashboardPage();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isAdmin = controller.isAdmin.value;
      final navItems = getNavItems(isAdmin);
      final selectedIndex = controller.currentIndex.value
          .clamp(0, navItems.length - 1)
          .toInt();

      return Scaffold(
        body: KeyedSubtree(
          key: ValueKey(selectedIndex),
          child: _buildTabPage(selectedIndex, isAdmin),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) {
            if (index == 3) {
              Get.to(() => const ScanPage(), binding: ScanBinding());
              return;
            }

            // Always refresh directory when user navigates to this tab.
            if (isAdmin && index == 4) {
              if (!Get.isRegistered<UserDirectoryController>()) {
                UserDirectoryBinding().dependencies();
              }
              final directoryController = Get.find<UserDirectoryController>();
              directoryController.fetchTotalUsers();
              directoryController.fetchUsers(refresh: true);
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
      );
    });
  }
}

class _NavItem {
  const _NavItem({required this.label, required this.assetPath});

  final String label;
  final String assetPath;
}
