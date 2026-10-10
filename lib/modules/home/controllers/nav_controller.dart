// lib/modules/home/controllers/nav_controller.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class NavController extends GetxController {
  final currentIndex = 0.obs;
  final isAdmin = false.obs;

  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  @override
  void onInit() {
    super.onInit();
    checkAdminAccess();
  }

  Future<void> checkAdminAccess() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        isAdmin.value = false;
        return;
      }

      final doc = await _firestore.collection('users').doc(uid).get();
      final data = doc.data() ?? <String, dynamic>{};
      isAdmin.value =
          data['isAdmin'] == true || (data['role']?.toString() == 'admin');

      if (!isAdmin.value && currentIndex.value > 4) {
        currentIndex.value = 0;
      }
    } catch (_) {
      isAdmin.value = false;
    }
  }

  void changePage(int index) {
    currentIndex.value = index;
  }
}
