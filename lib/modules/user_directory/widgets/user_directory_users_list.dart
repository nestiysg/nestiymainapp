import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../user_directory_controller.dart';
import 'user_directory_user_tile.dart';

class UserDirectoryUsersList extends StatelessWidget {
  const UserDirectoryUsersList({super.key, required this.controller});

  final UserDirectoryController controller;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          if (!controller.isLoading.value &&
              controller.hasMore.value &&
              scrollInfo.metrics.pixels >=
                  scrollInfo.metrics.maxScrollExtent - 16) {
            controller.fetchUsers();
          }
          return false;
        },
        child: Obx(() {
          if (controller.isLoading.value && controller.users.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.users.isEmpty) {
            return const Center(child: Text('No users found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount:
                controller.users.length + (controller.hasMore.value ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == controller.users.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final user = controller.users[index];
              return UserDirectoryUserTile(
                controller: controller,
                user: user,
                index: index,
              );
            },
          );
        }),
      ),
    );
  }
}
