import 'package:flutter/material.dart';

import '../../../shared/widgets/custom_confirm_dialog.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../theme/app_theme.dart';
import '../user_directory_controller.dart';

class UserDirectoryUserTile extends StatelessWidget {
  const UserDirectoryUserTile({
    super.key,
    required this.controller,
    required this.user,
    required this.index,
  });

  final UserDirectoryController controller;
  final Map<String, dynamic> user;
  final int index;

  @override
  Widget build(BuildContext context) {
    final userId = (user['id'] ?? user['uid'] ?? '').toString();
    final userEmail = (user['email'] ?? '').toString();
    final userName = (user['fullName'] ?? user['name'] ?? '').toString();
    final userIsAdmin = user['isAdmin'] == true || user['role'] == 'admin';
    final isCurrentUser = controller.isCurrentUser(userId);
    final adminActionLabel = userIsAdmin ? 'Remove Admin' : 'Make Admin';
    final adminActionIcon = userIsAdmin
        ? Icons.remove_moderator
        : Icons.admin_panel_settings;
    final adminActionColor = userIsAdmin
        ? Colors.orange.shade700
        : Colors.green.shade600;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Dismissible(
        key: ValueKey(userId.isNotEmpty ? userId : '${userEmail}_$index'),
        direction: DismissDirection.horizontal,
        background: Container(
          decoration: BoxDecoration(
            color: adminActionColor,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Icon(adminActionIcon, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                adminActionLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        secondaryBackground: Container(
          decoration: BoxDecoration(
            color: Colors.red.shade600,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Delete User',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.delete, color: Colors.white),
            ],
          ),
        ),
        confirmDismiss: (direction) async {
          if (userId.isEmpty) return false;

          if (direction == DismissDirection.startToEnd) {
            if (userIsAdmin) {
              if (isCurrentUser) {
                customSnackBar(
                  text: 'You cannot remove admin access from your own account.',
                  type: SnackBarType.error,
                );
                return false;
              }

              final confirm = await showCustomConfirmDialog(
                context: context,
                title: 'Remove Admin',
                message: 'Remove admin access from $userName?',
              );

              if (confirm) {
                await controller.removeUserAdmin(userId);
              }
              return false;
            }

            final confirm = await showCustomConfirmDialog(
              context: context,
              title: 'Make Admin',
              message: 'Make $userName an admin?',
            );

            if (confirm) {
              await controller.makeUserAdmin(userId);
            }
            return false;
          }

          if (isCurrentUser) {
            customSnackBar(
              text: 'You cannot delete your own account from this screen.',
              type: SnackBarType.error,
            );
            return false;
          }

          final confirm = await showCustomConfirmDialog(
            context: context,
            title: 'Delete User',
            message: 'Delete $userName from directory?',
            confirmText: 'Delete',
            confirmTextColor: Colors.red,
          );

          return confirm;
        },
        onDismissed: (direction) {
          if (direction != DismissDirection.endToStart) return;

          controller.users.removeWhere((u) {
            final id = (u['id'] ?? u['uid'] ?? '').toString();
            return id == userId;
          });

          Future.microtask(() async {
            final deleted = await controller.deleteUser(userId);
            if (!deleted) {
              await controller.fetchUsers(refresh: true);
            }
          });
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    userName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (userIsAdmin)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'ADMIN',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
            subtitle: Text(
              userEmail,
              style: TextStyle(color: AppTheme.greyColor, fontSize: 14),
            ),
          ),
        ),
      ),
    );
  }
}
