import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../auth/services/auth_service.dart';

class SettingsController extends GetxController {
  final _authService = Get.find<AuthService>();

  final displayName = 'User'.obs;
  final email = ''.obs;

  final isLoadingProfile = true.obs;
  final isSigningOut = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    isLoadingProfile.value = true;
    try {
      _show();
      await _authService.refresh();
      _show();
    } catch (_) {
      // Keep the details already on the phone.
    } finally {
      isLoadingProfile.value = false;
    }
  }

  void _show() {
    final user = _authService.user.value;
    displayName.value = user?.displayName ?? 'User';
    email.value = user?.email ?? '';
  }

  Future<void> openPersonalIdentity() async {
    await Get.toNamed(Routes.PROFILE);
    await loadProfile();
  }

  Future<void> openContactSupport() async {
    final userName = displayName.value.trim().isEmpty
        ? 'User'
        : displayName.value.trim();
    final subject = 'Nestiy support ticket - $userName';
    final mailUri = Uri(
      scheme: 'mailto',
      path: 'hello@nestiy.com',
      query: encodeQueryParameters(<String, String>{'subject': subject}),
    );

    try {
      if (await canLaunchUrl(mailUri)) {
        final launched = await launchUrl(mailUri);
        if (launched) {
          return;
        }
      }

      customSnackBar(
        text: 'Unable to open email app. Contact us at hello@nestiy.com',
        type: SnackBarType.error,
      );
    } catch (e) {
      customSnackBar(
        text: 'Unable to open email app. Contact us at hello@nestiy.com',
        type: SnackBarType.error,
      );
    }
  }

  Future<void> openAbout() async {
    await Get.toNamed(
      Routes.WEB_PAGE,
      arguments: {'title': 'About Us', 'url': 'https://www.nestiy.com'},
    );
  }

  Future<void> openPrivacyPolicy() async {
    const privacyUri = 'https://www.nestiy.com/privacy-policy.html';

    await Get.toNamed(
      Routes.WEB_PAGE,
      arguments: {'title': 'Privacy Policy', 'url': privacyUri},
    );
  }

  Future<void> confirmDeleteAccount() async {
    await Get.toNamed(Routes.DELETE_ACCOUNT);
  }

  Future<void> signOut() async {
    isSigningOut.value = true;
    try {
      await _authService.logout();
      Get.offAllNamed(Routes.LOGIN);
    } finally {
      isSigningOut.value = false;
    }
  }

  String? encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (MapEntry<String, String> e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }
}
