import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../theme/app_theme.dart';
import 'user_directory_controller.dart';
import 'widgets/user_directory_search_bar.dart';
import 'widgets/user_directory_summary_card.dart';
import 'widgets/user_directory_users_list.dart';

class UserDirectoryPage extends StatelessWidget {
  const UserDirectoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UserDirectoryController>(
      init: Get.find<UserDirectoryController>(),
      builder: (controller) {
        return GestureDetector(
          child: Scaffold(
            backgroundColor: AppTheme.backgroundColor,
            body: SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              'assets/images/logo.svg',
                              height: 24,
                              width: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Admins',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  UserDirectorySummaryCard(controller: controller),
                  UserDirectorySearchBar(controller: controller),
                  UserDirectoryUsersList(controller: controller),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
