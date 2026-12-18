import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_button.dart';

/// "Quick QR Scan" under the groups: My Wallet's main button style.
class QuickQRScanCard extends StatelessWidget {
  const QuickQRScanCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: CustomButton(
        label: 'Quick QR Scan',
        prefixIcon: const Icon(Icons.qr_code_scanner_rounded, size: 22),
        height: 56,
        onPressed: () => Get.toNamed(Routes.SCAN),
      ),
    );
  }
}
