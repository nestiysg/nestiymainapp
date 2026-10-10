import 'package:get/get.dart';
import 'user_directory_controller.dart';

class UserDirectoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserDirectoryController>(() => UserDirectoryController());
  }
}
