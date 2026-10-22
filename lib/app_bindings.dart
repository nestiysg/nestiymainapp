import 'package:get/get.dart';
import 'modules/home/controllers/home_controller.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    // Home Controller
    Get.lazyPut<HomeController>(() => HomeController(), tag: 'HomeController');
  }
}
