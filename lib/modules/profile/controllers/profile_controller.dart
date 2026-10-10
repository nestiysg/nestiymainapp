import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:nestiy_mobile_app/routes/app_routes.dart';

class ProfileController extends GetxController {
  final user = Rx<User?>(null);

  @override
  void onInit() {
    super.onInit();
    user.value = FirebaseAuth.instance.currentUser;
  }

  String get displayName => user.value?.displayName ?? 'User';
  String get email => user.value?.email ?? '';
  String get avatarLetter =>
      (user.value?.displayName?.isNotEmpty == true
              ? user.value!.displayName![0]
              : user.value?.email?[0] ?? 'U')
          .toUpperCase();

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    Get.offAllNamed(Routes.LOGIN);
  }
}
