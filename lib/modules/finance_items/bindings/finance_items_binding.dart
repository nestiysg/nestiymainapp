import 'package:get/get.dart';
import '../controllers/finance_items_controller.dart';

class FinanceItemsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FinanceItemsController>(() => FinanceItemsController());
  }
}
