// lib/modules/home/controllers/nav_controller.dart

import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/services/tips_service.dart';

class NavController extends GetxController {
  final currentIndex = 0.obs;

  @override
  void onReady() {
    super.onReady();
    // Nestiy's tour, the first time someone reaches the home screen.
    if (!Get.find<TipsService>().tourSeen) {
      Future.delayed(const Duration(milliseconds: 400), () => Get.toNamed(Routes.ONBOARDING));
    }
  }

  void changePage(int index) {
    currentIndex.value = index;
  }
}
