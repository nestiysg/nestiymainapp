import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../auth/services/auth_service.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _resolveInitialRoute();
  }

  Future<void> _resolveInitialRoute() async {
    final auth = Get.find<AuthService>();
    if (auth.signedIn) {
      Get.offAllNamed(Routes.HOME);
    } else if (auth.hasOldFirebaseSignIn) {
      // Updated from version 1 while signed in: move the account to nestiy.com once.
      Get.offAllNamed(Routes.MOVE_ACCOUNT);
    } else {
      Get.offAllNamed(Routes.LOGIN);
    }
  }
}
