import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../models/currency.dart';
import '../models/finance_category.dart';
import '../models/finance_group_model.dart';

class CreateFinanceGroupController extends GetxController {
  final _firestore = FirebaseFirestore.instance;

  FinanceGroupModel? _editingGroup;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final nameFocus = FocusNode();
  final limitController = TextEditingController();

  final isLoading = false.obs;
  late final String groupCode;

  final type = FinanceGroupType.expenses.obs;
  final typeOpen = false.obs;
  final currency = Rx<Currency>(kDefaultCurrency);
  final resetFrequency = BudgetResetFrequency.monthly.obs;
  final Rx<FinanceCategory?> selectedCategory = Rx<FinanceCategory?>(null);

  bool get isEditMode => _editingGroup != null;
  String get pageTitle => isEditMode ? 'Edit Group' : 'Create Group';
  String get submitButtonLabel => isEditMode ? 'Save Changes' : 'Save Group';

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    if (args is FinanceGroupModel) {
      _editingGroup = args;
      groupCode = args.groupCode;
      nameController.text = args.name;
      type.value = args.type;
      currency.value = kWorldCurrencies.firstWhere(
        (c) => c.code == args.currency,
        orElse: () => kDefaultCurrency,
      );
      limitController.text = args.limitAmount.toStringAsFixed(2);
      resetFrequency.value = args.resetFrequency;
      selectedCategory.value = FinanceCategory.fromId(args.iconId);
    } else {
      groupCode = _generateGroupCode();
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    nameFocus.dispose();
    limitController.dispose();
    super.onClose();
  }

  // ── Generates "FIN-XXXX-####" style code (distinct from the
  // grocery module's "NST-####-XXXX" group codes) ──────────
  String _generateGroupCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final rng = Random();
    final letters = List.generate(
      4,
      (_) => chars[rng.nextInt(chars.length)],
    ).join();
    final digits = List.generate(4, (_) => rng.nextInt(10)).join();
    return 'FIN-$letters-$digits';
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

  String? validateLimit(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Limit is required';
    }
    final amount = double.tryParse(value.trim());
    if (amount == null || amount <= 0) {
      return 'Enter a valid amount';
    }
    return null;
  }

  bool get isExpenses => type.value == FinanceGroupType.expenses;

  String get limitTitle => isExpenses ? 'Group Limit (budget)' : 'Group Target';

  String get resetHint {
    const unit = {
      BudgetResetFrequency.daily: 'day',
      BudgetResetFrequency.weekly: 'week',
      BudgetResetFrequency.monthly: 'month',
      BudgetResetFrequency.yearly: 'year',
    };
    final subject = isExpenses ? 'Spending resets' : 'Earnings reset';
    return '$subject every ${unit[resetFrequency.value]}.';
  }

  void toggleType() {
    typeOpen.value = !typeOpen.value;
  }

  void selectType(FinanceGroupType value) {
    type.value = value;
    typeOpen.value = false;
  }

  void selectCurrency(Currency value) {
    currency.value = value;
  }

  void selectReset(BudgetResetFrequency value) {
    resetFrequency.value = value;
  }

  void selectCategory(FinanceCategory category) {
    selectedCategory.value = category;
  }

  Future<void> saveGroup() async {
    if (!formKey.currentState!.validate()) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      isLoading.value = true;

      final now = DateTime.now();

      if (isEditMode) {
        final existing = _editingGroup!;
        final group = FinanceGroupModel(
          id: existing.id,
          groupCode: existing.groupCode,
          name: nameController.text.trim(),
          // Locked: always keep the original type, regardless of
          // `type.value` — the UI disables changing it, but this is
          // the actual enforcement.
          type: existing.type,
          currency: currency.value.code,
          limitAmount: double.tryParse(limitController.text.trim()) ?? 0,
          resetFrequency: resetFrequency.value,
          iconId: selectedCategory.value?.id,
          isActive: existing.isActive,
          createdAt: existing.createdAt,
          updatedAt: now,
        );

        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(uid)
            .collection('financeGroups')
            .doc(existing.id)
            .update(group.toMap());

        Get.back(result: true);
        customSnackBar(text: 'Finance group updated successfully');

        Get.find<DataChangeService>().notifyDataChanged();
        return;
      }

      final group = FinanceGroupModel(
        id: '',
        groupCode: groupCode,
        name: nameController.text.trim(),
        type: type.value,
        currency: currency.value.code,
        limitAmount: double.tryParse(limitController.text.trim()) ?? 0,
        resetFrequency: resetFrequency.value,
        iconId: selectedCategory.value?.id,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .collection('financeGroups')
          .add(group.toMap());

      Get.back(result: true);
      customSnackBar(text: 'Finance group created successfully');

      Get.find<DataChangeService>().notifyDataChanged();
    } catch (e) {
      customSnackBar(
        text: isEditMode
            ? 'Failed to update group. Please try again.'
            : 'Failed to create group. Please try again.',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
