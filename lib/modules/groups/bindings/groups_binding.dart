import 'package:get/get.dart';
import 'package:nestiy_mobile_app/modules/groups/controllers/groups_controller.dart';

class GroupsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => GroupsController());
  }
}
