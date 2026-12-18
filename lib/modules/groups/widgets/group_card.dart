import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../theme/app_theme.dart';
import '../controllers/groups_controller.dart';
import '../models/group_model.dart';
import 'stock_badge.dart';

class GroupCard extends StatelessWidget {
  GroupCard({super.key, required this.group});

  final GroupModel group;
  final _controller = Get.find<GroupsController>();

  bool get _hasLowStock => group.lowStockCount > 0;

  void _onTap() {
    Get.toNamed(Routes.groupItems(group.id, group.name));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: Container(
        decoration: AppTheme.glass(radius: 22),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // ── Left accent bar (red when low stock) ──────────
                Container(
                  width: 4,
                  color: _hasLowStock
                      ? AppTheme.errorColor
                      : Colors.transparent,
                ),

                // ── Content ───────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                group.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Obx(() {
                                final isLoading = _controller.loadingGroupIds
                                    .containsKey(group.id);
                                return Row(
                                  children: [
                                    Text(
                                      isLoading
                                          ? '- Items'
                                          : '${group.totalItems} Items',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.greyColor,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    (!isLoading)
                                        ? StockBadge(
                                            lowStockCount: group.lowStockCount,
                                          )
                                        : SizedBox(height: 26),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: AppTheme.greyColor,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
