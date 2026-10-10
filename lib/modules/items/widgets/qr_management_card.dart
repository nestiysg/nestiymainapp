import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../shared/widgets/custom_button.dart';
import '../../../theme/app_theme.dart';
import '../../../shared/constants/app_constants.dart';

class QrManagementCard extends StatelessWidget {
  const QrManagementCard({
    super.key,
    required this.qrData,
    required this.onShare,
    required this.productName,
    required this.groupName,
  });

  final String qrData;
  final VoidCallback onShare;
  final String productName;
  final String groupName;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        children: [
          // ── QR icon ───────────────────────────────────────────
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.qr_code_2_rounded,
              color: AppTheme.primaryColor,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),

          // ── Title ─────────────────────────────────────────────
          const Text(
            'QR Code Management',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),

          // ── Description ───────────────────────────────────────
          Text(
            'Share this QR code image for quick scanning\nand stock updates across devices.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.greyColor,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),

          // ── QR preview ────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(
                AppConstants.defaultBorderRadius,
              ),
              border: Border.all(color: AppTheme.dividerColor),
            ),
            child: Column(
              children: [
                QrImageView(
                  data: qrData.isNotEmpty ? qrData : 'ITEM-0000',
                  version: QrVersions.auto,
                  size: 150,
                  eyeStyle: QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: AppTheme.greyColor,
                  ),
                  dataModuleStyle: QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppTheme.greyColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  productName.trim().isEmpty ? '-' : productName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.greyColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  groupName.trim().isEmpty ? '-' : groupName,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppTheme.greyTint1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Share button ──────────────────────────────────────
          CustomButton(
            label: 'Share QR',
            variant: ButtonVariant.secondary,
            prefixIcon: Icon(
              Icons.ios_share_rounded,
              size: 20,
              color: Get.theme.colorScheme.primary,
            ),
            onPressed: onShare,
          ),
        ],
      ),
    );
  }
}
