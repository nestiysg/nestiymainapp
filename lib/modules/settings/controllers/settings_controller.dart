import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../auth/services/auth_service.dart';

class SettingsController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _authService = AuthService();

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
      final user = _auth.currentUser;
      if (user == null) {
        displayName.value = 'User';
        email.value = '';
        return;
      }

      displayName.value = (user.displayName?.trim().isNotEmpty ?? false)
          ? user.displayName!.trim()
          : 'User';
      email.value = user.email ?? '';

      final snapshot = await _firestore.collection('users').doc(user.uid).get();
      final data = snapshot.data();
      if (data == null) return;

      final firestoreName = (data['name'] as String?)?.trim();
      final firestoreEmail = (data['email'] as String?)?.trim();

      if (firestoreName != null && firestoreName.isNotEmpty) {
        displayName.value = firestoreName;
      }
      if (firestoreEmail != null && firestoreEmail.isNotEmpty) {
        email.value = firestoreEmail;
      }
    } catch (_) {
      customSnackBar(
        text: 'Unable to load profile details',
        type: SnackBarType.error,
      );
    } finally {
      isLoadingProfile.value = false;
    }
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
      await _authService.signOut();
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
