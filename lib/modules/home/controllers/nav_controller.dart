// lib/modules/home/controllers/nav_controller.dart

import 'package:get/get.dart';

class NavController extends GetxController {
  final currentIndex = 0.obs;

  void changePage(int index) {
    currentIndex.value = index;
  }
}
