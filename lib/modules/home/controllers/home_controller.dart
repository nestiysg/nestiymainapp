import 'package:get/get.dart';

import '../../../shared/widgets/custom_snackbar.dart';

class HomeController extends GetxController {
  final isLoading = false.obs;
  final items = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchItems();
  }

  Future<void> fetchItems() async {
    try {
      isLoading.value = true;
      items.addAll(['Item 1', 'Item 2', 'Item 3']);
    } catch (e) {
      customSnackBar(
        text: 'Failed to fetch items: $e',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addItem(String itemName) async {
    try {
      items.add(itemName);
      customSnackBar(text: 'Item added successfully');
    } catch (e) {
      customSnackBar(text: 'Failed to add item: $e', type: SnackBarType.error);
    }
  }

  Future<void> deleteItem(String itemName) async {
    try {
      items.remove(itemName);
      customSnackBar(text: 'Item deleted successfully');
    } catch (e) {
      customSnackBar(
        text: 'Failed to delete item: $e',
        type: SnackBarType.error,
      );
    }
  }
}
