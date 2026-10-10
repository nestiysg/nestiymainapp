import 'package:get/get.dart';
import '../controllers/create_finance_group_controller.dart';

class CreateFinanceGroupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CreateFinanceGroupController());
  }
}
