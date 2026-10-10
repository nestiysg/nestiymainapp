import 'package:get/get.dart';
import 'modules/auth/controllers/auth_controller.dart';
import 'modules/home/controllers/home_controller.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    // Auth Controller
    Get.lazyPut<AuthController>(() => AuthController(), tag: 'AuthController');

    // Home Controller
    Get.lazyPut<HomeController>(() => HomeController(), tag: 'HomeController');
  }
}
