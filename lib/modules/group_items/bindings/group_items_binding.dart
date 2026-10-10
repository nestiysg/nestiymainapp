import 'package:get/get.dart';

import '../controllers/group_items_controller.dart';

class GroupItemsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GroupItemsController>(() => GroupItemsController());
  }
}
