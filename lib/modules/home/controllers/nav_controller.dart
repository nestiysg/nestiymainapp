// lib/modules/home/controllers/nav_controller.dart

import 'package:get/get.dart';

import '../../auth/services/auth_service.dart';

class NavController extends GetxController {
  final currentIndex = 0.obs;
  final isAdmin = false.obs;

  Worker? _userWorker;

  @override
  void onInit() {
    super.onInit();
    final auth = Get.find<AuthService>();
    checkAdminAccess();
    _userWorker = ever(auth.user, (_) => checkAdminAccess());
  }

  @override
  void onClose() {
    _userWorker?.dispose();
    super.onClose();
  }

  // Admins of nestiy.com see the user directory tab.
  void checkAdminAccess() {
    isAdmin.value = Get.find<AuthService>().isAdmin;
    if (!isAdmin.value && currentIndex.value > 4) {
      currentIndex.value = 0;
    }
  }

  void changePage(int index) {
    currentIndex.value = index;
  }
}
