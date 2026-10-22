import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../api/photo_api.dart';
import '../../../shared/widgets/custom_amount_adjust_dialog.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../theme/app_theme.dart';
import '../controllers/scan_result_controller.dart';

class ScanResultPage extends GetView<ScanResultController> {
  const ScanResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(
        title: controller.isFromNotification ? 'Low Stock Item' : 'Scan Result',
        leadingIcon: Icons.arrow_back,
        leadingOnTap: () => Get.back(),
      ),
      body: GetBuilder<ScanResultController>(
        builder: (_) {
          if (controller.isInitializing) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!controller.hasScannedItem) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 56,
                      color: AppTheme.greyColor,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Product not found',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'The item from this notification is unavailable.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: AppTheme.greyColor),
                    ),
                    const SizedBox(height: 20),
                    CustomButton(
                      onPressed: controller.done,
                      label: 'Done',
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                if (!controller.isFromNotification)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      border: Border.all(color: const Color(0xFFBBF7D0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Scan Successful',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.darkGreenColor,
                                ),
                              ),
                              Text(
                                'Item matched in inventory',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.darkGreenColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 20,
                                left: 20,
                                right: 20,
                                bottom: 16,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  _ItemThumbnail(
                                    imageUrl: controller.scannedItem.imageUrl,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          controller.scannedItem.name,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'ID: #${controller.scannedItem.itemCode}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFF6C757D),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _StatusBadge(
                                    currentStock:
                                        controller.scannedItem.currentStock,
                                    lowStockLimit:
                                        controller.scannedItem.lowStockLimit,
                                  ),
                                ],
                              ),
                            ),
                            Divider(color: AppTheme.dividerColor, height: 0),
                            Container(
                              height: 84,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'GROUP',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppTheme.greyColor,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          controller.scannedItem.groupName
                                                      ?.trim()
                                                      .isNotEmpty ==
                                                  true
                                              ? controller
                                                    .scannedItem
                                                    .groupName!
                                              : controller
                                                    .scannedItem
                                                    .groupCode,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 32,
                                    alignment: Alignment.center,
                                    child: Container(
                                      width: 1,
                                      color: AppTheme.dividerColor,
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'CURRENT QTY',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppTheme.greyColor,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text.rich(
                                          TextSpan(
                                            text:
                                                '${controller.scannedItem.currentStock} ',
                                            style: TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  controller
                                                          .scannedItem
                                                          .lowStockLimit <
                                                      controller
                                                          .scannedItem
                                                          .currentStock
                                                  ? AppTheme.primaryColor
                                                  : AppTheme.accentColor,
                                            ),
                                            children: [
                                              TextSpan(
                                                text: controller
                                                    .scannedItem
                                                    .unit
                                                    .capitalizeFirst,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  color: Color(0xFF6C757D),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(color: AppTheme.dividerColor, height: 0),
                            const SizedBox(height: 20),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'STOCK LEVEL',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppTheme.greyColor,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Limit: ${controller.scannedItem.lowStockLimit}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppTheme.greyColor,
                                        ),
                                      ),
                                      Text(
                                        'Quantity: ${controller.scannedItem.currentStock}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppTheme.greyColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: _stockProgressValue(
                                        controller.scannedItem.currentStock,
                                        controller.scannedItem.lowStockLimit,
                                      ),
                                      minHeight: 6,
                                      backgroundColor: const Color(0xFFE9ECEF),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        controller.scannedItem.lowStockLimit <
                                                controller
                                                    .scannedItem
                                                    .currentStock
                                            ? AppTheme.primaryColor
                                            : AppTheme.accentColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(color: AppTheme.dividerColor, height: 32),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 20,
                                right: 20,
                                bottom: 20,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Last updated',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF6C757D),
                                    ),
                                  ),
                                  Text(
                                    DateFormat(
                                      'MMM d, yyyy, h:mm a',
                                    ).format(controller.scannedItem.updatedAt),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF6C757D),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Obx(
                        () => CustomButton(
                          onPressed: controller.isLoading.value
                              ? null
                              : () => _showUpdateQuantityDialog(context),
                          isLoading: controller.isLoading.value,
                          isDisabled: controller.isLoading.value,
                          label: 'Update Quantity',
                          prefixIcon: const Icon(
                            Icons.edit_note_rounded,
                            size: 20,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        onPressed: controller.editItem,
                        variant: ButtonVariant.secondary,
                        label: 'Edit Item',
                        prefixIcon: const Icon(Icons.edit_outlined, size: 20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showUpdateQuantityDialog(BuildContext context) async {
    final newQuantity = await CustomAmountAdjustDialog.show(
      context: context,
      title: 'Update Quantity',
      fieldName: 'Quantity',
      initialValue: controller.scannedItem.currentStock,
    );

    if (newQuantity != null) {
      await controller.updateQuantity(newQuantity);
    }
  }

  double _stockProgressValue(int currentStock, int lowStockLimit) {
    if (lowStockLimit <= 0) return 1.0;
    if (currentStock >= lowStockLimit) return 1.0;
    return (currentStock / lowStockLimit).clamp(0.0, 1.0);
  }
}

class _ItemThumbnail extends StatelessWidget {
  const _ItemThumbnail({required this.imageUrl});

  final String? imageUrl;

  static const double _size = 56;

  @override
  Widget build(BuildContext context) {
    final hasImage = (imageUrl ?? '').isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: _size,
        height: _size,
        color: AppTheme.backgroundColor,
        child: hasImage
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                headers: PhotoApi.headers,
                loadingBuilder: (_, child, progress) {
                  if (progress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  );
                },
                errorBuilder: (_, __, ___) => _placeholder(),
              )
            : _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return Center(
      child: Icon(
        Icons.inventory_2_outlined,
        size: 26,
        color: AppTheme.greyTint1,
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.currentStock, required this.lowStockLimit});

  final int currentStock;
  final int lowStockLimit;

  bool get _isLowStock => currentStock < lowStockLimit;

  @override
  Widget build(BuildContext context) {
    final textColor = _isLowStock
        ? AppTheme.accentColor
        : AppTheme.darkGreenColor;
    final backgroundColor = _isLowStock
        ? AppTheme.accentColor.withValues(alpha: 0.1)
        : const Color(0xFFDCFCE7);
    final borderColor = _isLowStock
        ? AppTheme.accentColor
        : const Color(0xFFBBF7D0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        _isLowStock ? 'Low Stock' : 'In Stock',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
