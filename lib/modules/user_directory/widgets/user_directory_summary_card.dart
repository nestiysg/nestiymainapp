import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../user_directory_controller.dart';

class UserDirectorySummaryCard extends StatelessWidget {
  const UserDirectorySummaryCard({super.key, required this.controller});

  final UserDirectoryController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TOTAL DIRECTORY',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF7B857B),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Obx(
                    () => Text(
                      '${controller.totalUsers.value} Total Users',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2B3C2B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.people_outline,
              color: Color(0xFFCBD2CB),
              size: 56,
            ),
          ],
        ),
      ),
    );
  }
}
