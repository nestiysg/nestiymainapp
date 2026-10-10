import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../shared/widgets/custom_app_bar.dart';
import '../../../theme/theme.dart';
import '../controllers/web_page_controller.dart';

class WebPage extends GetView<WebPageController> {
  const WebPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: controller.title.value,
        leadingIcon: Icons.arrow_back_rounded,
        leadingOnTap: () => Get.back(),
      ),
      body: Obx(
        () => Stack(
          children: [
            if (!controller.useExternalBrowser.value &&
                controller.webViewController != null)
              WebViewWidget(controller: controller.webViewController!),
            if (controller.isLoading.value)
              const Positioned.fill(
                child: ColoredBox(
                  color: Colors.white,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
