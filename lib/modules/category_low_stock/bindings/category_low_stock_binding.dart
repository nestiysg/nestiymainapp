import 'package:get/get.dart';
import '../controllers/category_low_stock_controller.dart';

class CategoryLowStockBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryLowStockController>(() => CategoryLowStockController());
  }
}
