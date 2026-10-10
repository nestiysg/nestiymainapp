import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/widgets/custom_snackbar.dart';

class WebPageController extends GetxController {
  final isLoading = true.obs;
  final useExternalBrowser = false.obs;
  final title = ''.obs;
  final url = ''.obs;
  WebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    _readArguments();

    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    if (isAndroid) {
      useExternalBrowser.value = true;
      _openInExternalBrowser();
      return;
    }

    _buildWebView();
  }

  Future<void> _openInExternalBrowser() async {
    final uri = Uri.tryParse(url.value);
    if (uri == null) {
      isLoading.value = false;
      customSnackBar(
        text: 'Unable to open this page.',
        type: SnackBarType.error,
      );
      Get.back();
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    isLoading.value = false;

    if (!launched) {
      customSnackBar(
        text: 'Unable to open this page.',
        type: SnackBarType.error,
      );
    }

    Get.back();
  }

  void _readArguments() {
    final arguments = Get.arguments as Map<String, dynamic>?;
    title.value = (arguments?['title'] as String?)?.trim().isNotEmpty == true
        ? arguments!['title'] as String
        : 'Web Page';
    url.value = (arguments?['url'] as String?)?.trim().isNotEmpty == true
        ? arguments!['url'] as String
        : 'https://www.nestiy.com';
  }

  void _buildWebView() {
    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => isLoading.value = true,
          onPageFinished: (_) => isLoading.value = false,
          onWebResourceError: (_) => isLoading.value = false,
        ),
      )
      ..loadRequest(Uri.parse(url.value));
  }
}
