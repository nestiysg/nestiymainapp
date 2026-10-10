import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../shared/constants/app_constants.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../models/group_model.dart';

class CreateGroupController extends GetxController {
  final _firestore = FirebaseFirestore.instance;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final nameFocus = FocusNode();

  final isLoading = false.obs;
  late final String groupCode;

  @override
  void onInit() {
    super.onInit();
    groupCode = _generateGroupCode();
  }

  @override
  void onClose() {
    nameController.dispose();
    nameFocus.dispose();
    super.onClose();
  }

  // ── Generates "NST-XXXX-XX" style code ───────────────────
  String _generateGroupCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rng = Random();
    final digits = List.generate(4, (_) => rng.nextInt(10)).join();
    final letters = List.generate(
      4,
      (_) => chars[rng.nextInt(chars.length)],
    ).join();
    return 'NST-$digits-$letters';
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Group name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  Future<void> saveGroup() async {
    if (!formKey.currentState!.validate()) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      isLoading.value = true;

      final now = DateTime.now();
      final group = GroupModel(
        id: '',
        groupCode: groupCode,
        name: nameController.text.trim(),
        totalItems: 0,
        lowStockCount: 0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .collection('groups')
          .add(group.toMap());

      Get.back(result: true);
      customSnackBar(text: 'Group created successfully');
    } catch (e) {
      customSnackBar(
        text: 'Failed to create group. Please try again.',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
