import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../api/grocery_api.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../membership/membership_notice.dart';
import '../../../shared/services/data_change_service.dart';

class CreateGroupController extends GetxController {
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

    try {
      isLoading.value = true;

      await GroceryApi().saveGroup(
        groupCode: groupCode,
        name: nameController.text.trim(),
      );

      if (Get.isRegistered<DataChangeService>()) {
        Get.find<DataChangeService>().notifyDataChanged();
      }
      Get.back(result: true);
      customSnackBar(text: 'Group created successfully');
    } catch (e) {
      if (showIfLimitReached(e)) return;
      customSnackBar(
        text: 'Failed to create group. Please try again.',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
