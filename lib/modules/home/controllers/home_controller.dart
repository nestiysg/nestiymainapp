import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/custom_snackbar.dart';

class HomeController extends GetxController {
  // ignore: unused_field — kept for future Firestore operations
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;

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
      // Example: Fetch data from Firestore
      // final snapshot = await _firebaseFirestore.collection('items').get();
      // items.value = snapshot.docs.map((doc) => doc['name'] as String).toList();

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
      // Example: Add item to Firestore
      // await _firebaseFirestore.collection('items').add({'name': itemName});
      items.add(itemName);
      customSnackBar(text: 'Item added successfully');
    } catch (e) {
      customSnackBar(text: 'Failed to add item: $e', type: SnackBarType.error);
    }
  }

  Future<void> deleteItem(String itemName) async {
    try {
      // Example: Delete item from Firestore
      // await _firebaseFirestore.collection('items').doc(itemName).delete();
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
