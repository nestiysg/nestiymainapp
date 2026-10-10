import 'package:get/get.dart';
import '../controllers/add_finance_item_controller.dart';

class AddFinanceItemBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddFinanceItemController());
  }
}
