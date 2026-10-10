import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme/theme.dart';
import '../controllers/profile_controller.dart';

class ProfilePage extends GetView<ProfileController> {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 16),

          // ── Avatar ───────────────────────────────────────────
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.12),
              child: Text(
                controller.avatarLetter,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Name / Email ─────────────────────────────────────
          Center(
            child: Text(
              controller.displayName,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              controller.email,
              style: TextStyle(fontSize: 14, color: AppTheme.greyColor),
            ),
          ),
          const SizedBox(height: 32),

          const Divider(),

          // ── Sign Out ─────────────────────────────────────────
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.redAccent),
            ),
            onTap: controller.signOut,
          ),
        ],
      ),
    );
  }
}
