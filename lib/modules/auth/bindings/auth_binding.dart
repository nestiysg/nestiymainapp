// lib/modules/auth/bindings/auth_binding.dart

import 'package:get/get.dart';
import '../controllers/move_account_controller.dart';
import '../controllers/login_controller.dart';
import '../controllers/sign_up_controller.dart';
import '../controllers/forgot_password_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MoveAccountController>(() => MoveAccountController());
    Get.lazyPut<LoginController>(() => LoginController());
    Get.lazyPut<SignUpController>(() => SignUpController());
    Get.lazyPut<ForgotPasswordController>(() => ForgotPasswordController());
  }
}
