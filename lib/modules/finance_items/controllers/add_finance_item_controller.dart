import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../finance/models/finance_group_model.dart';
import '../models/finance_item_model.dart';
import '../models/finance_recurring_rule_model.dart';

class AddFinanceItemController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _picker = ImagePicker();

  FinanceItemModel? _editingItem;
  String? _prefillGroupId;
  String? _previousRemoteBillUrl;
  bool _markedRemoteBillForDeletion = false;

  bool get isEditMode => _editingItem != null;
  String get pageTitle => isEditMode ? 'Edit Item' : 'Add Item';
  String get submitButtonLabel => isEditMode ? 'Update Item' : 'Save Item';

  // ── Image upload tuning (matches grocery Add Item) ────────────
  static const int _maxImageBytes = 5 * 1024 * 1024; // 5 MB
  static const int _maxOriginalBytes = 25 * 1024 * 1024;
  static const int _compressLongestSide = 1024;
  static const int _compressJpegQuality = 80;

  // ── Form ─────────────────────────────────────────────────────
  final formKey = GlobalKey<FormState>();
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  // ── State ────────────────────────────────────────────────────
  final isLoading = false.obs;
  final isFetchingGroups = false.obs;

  final type = FinanceGroupType.expenses.obs;

  // ── Groups dropdown ──────────────────────────────────────────
  final groups = <FinanceGroupModel>[].obs;
  final selectedGroup = Rxn<FinanceGroupModel>();
  final isGroupError = false.obs;

  List<FinanceGroupModel> get filteredGroups =>
      groups.where((g) => g.type == type.value).toList();

  // ── Date ─────────────────────────────────────────────────────
  final date = DateTime.now().obs;

  // ── Recurring ────────────────────────────────────────────────
  final isRecurring = false.obs;
  final recurringFrequency = BudgetResetFrequency.monthly.obs;

  // ── Image upload state ───────────────────────────────────────
  final pendingLocalImage = Rxn<File>();
  final remoteImageUrl = RxnString();
  final isImageBusy = false.obs;

  // ── Generated values ─────────────────────────────────────────
  late final String itemCode;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    if (args is FinanceItemModel) {
      _editingItem = args;
      itemCode = args.itemCode;
      type.value = args.type;
      amountController.text = args.amount.toStringAsFixed(2);
      noteController.text = args.note ?? '';
      date.value = args.date;
      isRecurring.value = args.isRecurring;
      if (args.recurringFrequency != null) {
        recurringFrequency.value = args.recurringFrequency!;
      }
      if (args.recurringRuleId != null) {
        _syncRecurringToggleWithRule(args.recurringRuleId!);
      }
      remoteImageUrl.value = args.billUrl;
      _previousRemoteBillUrl = args.billUrl;
    } else if (args is Map) {
      _prefillGroupId = args['groupId']?.toString();
      if (args['type'] is FinanceGroupType) {
        type.value = args['type'] as FinanceGroupType;
      }
      itemCode = _generateItemCode();
    } else {
      itemCode = _generateItemCode();
    }

    _fetchGroups();
  }

  @override
  void onClose() {
    amountController.dispose();
    noteController.dispose();
    super.onClose();
  }

  // ── Generates "FTX-XXXX-####" style code (letters-then-digits,
  // matching the finance group code scheme) ────────────────────
  String _generateItemCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final rng = Random();
    final letters = List.generate(
      4,
      (_) => chars[rng.nextInt(chars.length)],
    ).join();
    final digits = List.generate(4, (_) => rng.nextInt(10)).join();
    return 'FTX-$letters-$digits';
  }

  // ── Fetch user's finance groups for the dropdown ──────────────
  Future<void> _fetchGroups() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      isFetchingGroups.value = true;
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .collection('financeGroups')
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .get();

      groups.assignAll(
        snapshot.docs
            .map((d) => FinanceGroupModel.fromMap(d.id, d.data()))
            .toList(),
      );

      if (isEditMode) {
        selectedGroup.value = groups.firstWhereOrNull(
          (g) => g.id == _editingItem!.groupId,
        );
      } else if ((_prefillGroupId ?? '').isNotEmpty) {
        selectedGroup.value = groups.firstWhereOrNull(
          (g) => g.id == _prefillGroupId,
        );
      }
    } catch (e) {
      print('Error fetching finance groups: $e');
      customSnackBar(text: 'Failed to load groups.', type: SnackBarType.error);
    } finally {
      isFetchingGroups.value = false;
    }
  }

  // The item's own isRecurring flag is a snapshot from when it was
  // generated/created — it doesn't update if the rule is later
  // stopped from the Recurring Rules page. Check the rule's actual
  // current state so the toggle doesn't show "on" (and silently
  // reactivate the rule on save) for something already turned off
  // elsewhere.
  Future<void> _syncRecurringToggleWithRule(String ruleId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      final ruleDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .collection('financeRecurringRules')
          .doc(ruleId)
          .get();
      final active = ruleDoc.data()?['active'] as bool?;
      if (active != null) {
        isRecurring.value = active;
      }
    } catch (_) {
      // Keep the item's own flag if this lookup fails.
    }
  }

  void selectType(FinanceGroupType value) {
    if (type.value == value) return;
    type.value = value;
    selectedGroup.value = null;
  }

  void onGroupChanged(FinanceGroupModel? group) {
    selectedGroup.value = group;
    if (group != null) isGroupError.value = false;
  }

  String? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return ' Amount is required';
    }
    final amount = double.tryParse(value.trim());
    if (amount == null || amount <= 0) {
      return 'Enter a valid amount';
    }
    return null;
  }

  String? validateNote(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Info is required';
    }
    return null;
  }

  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date.value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      date.value = picked;
    }
  }

  void toggleRecurring() {
    isRecurring.value = !isRecurring.value;
  }

  void selectSchedule(BudgetResetFrequency value) {
    recurringFrequency.value = value;
  }

  DateTime _advanceDate(DateTime base, BudgetResetFrequency frequency) {
    switch (frequency) {
      case BudgetResetFrequency.daily:
        return base.add(const Duration(days: 1));
      case BudgetResetFrequency.weekly:
        return base.add(const Duration(days: 7));
      case BudgetResetFrequency.monthly:
        return DateTime(base.year, base.month + 1, base.day);
      case BudgetResetFrequency.yearly:
        return DateTime(base.year + 1, base.month, base.day);
    }
  }

  // ── Creates/updates/deactivates the background recurring rule that
  // actually generates future occurrences (see FinanceRecurringRuleModel).
  // Returns the rule id to store on the item, or null if not recurring.
  Future<String?> _syncRecurringRule({
    required String uid,
    required FinanceGroupModel group,
    required double amount,
    required String? note,
    String? existingRuleId,
  }) async {
    final rulesRef = _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection('financeRecurringRules');
    final now = DateTime.now();

    if (!isRecurring.value) {
      if (existingRuleId != null) {
        try {
          await rulesRef.doc(existingRuleId).update({
            'active': false,
            'updatedAt': Timestamp.fromDate(now),
          });
        } catch (_) {
          // Rule was already deleted (e.g. from the Recurring Rules
          // page) — nothing left to deactivate.
        }
      }
      return null;
    }

    if (existingRuleId != null) {
      final ruleDoc = rulesRef.doc(existingRuleId);
      final ruleSnap = await ruleDoc.get();
      if (ruleSnap.exists) {
        await ruleDoc.update({
          'groupId': group.id,
          'groupCode': group.groupCode,
          'groupName': group.name,
          'type': type.value.name,
          'currency': group.currency,
          'amount': amount,
          'note': note,
          'noteLowercase': (note ?? '').toLowerCase(),
          'frequency': recurringFrequency.value.name,
          'active': true,
          'updatedAt': Timestamp.fromDate(now),
        });
        _catchUpRecurringRule(existingRuleId);
        return existingRuleId;
      }
      // Rule was deleted since this item was created (e.g. from the
      // Recurring Rules page) — recreate it fresh below instead of
      // failing this save over an update to an unrelated field.
    }

    final ruleRef = rulesRef.doc();
    final rule = FinanceRecurringRuleModel(
      id: ruleRef.id,
      groupId: group.id,
      groupCode: group.groupCode,
      groupName: group.name,
      type: type.value,
      currency: group.currency,
      amount: amount,
      note: note,
      noteLowercase: (note ?? '').toLowerCase(),
      frequency: recurringFrequency.value,
      nextRunDate: _advanceDate(date.value, recurringFrequency.value),
      active: true,
      createdAt: now,
      updatedAt: now,
    );
    await ruleRef.set(rule.toMap());
    _catchUpRecurringRule(ruleRef.id);
    return ruleRef.id;
  }

  // Best-effort: clears this rule's backlog immediately instead of
  // waiting up to 24h for the next generateRecurringFinanceTransactions
  // run — matters most right after creation, when a backdated parent
  // date can leave nextRunDate already overdue. Fire-and-forget: the
  // daily cron still catches up anything this misses, so a failure
  // here shouldn't block or error the save that's already succeeded.
  void _catchUpRecurringRule(String ruleId) {
    unawaited(_callCatchUpRecurringRule(ruleId));
  }

  Future<void> _callCatchUpRecurringRule(String ruleId) async {
    try {
      await FirebaseFunctions.instance
          .httpsCallable('catchUpRecurringRule')
          .call({'ruleId': ruleId});
    } catch (_) {
      // Best-effort — the daily cron still catches up anything this misses.
    }
  }

  // ── Image: pick + compress (no upload yet) ───────────────────
  Future<void> pickImageFromGallery() => _pickImage(ImageSource.gallery);
  Future<void> pickImageFromCamera() => _pickImage(ImageSource.camera);

  Future<void> _pickImage(ImageSource source) async {
    if (isImageBusy.value) return;
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 92,
      );
      if (picked == null) return;

      isImageBusy.value = true;

      final originalFile = File(picked.path);
      final originalBytes = await originalFile.length();
      if (originalBytes > _maxOriginalBytes) {
        customSnackBar(
          text: 'Image is too large. Please pick a smaller photo.',
          type: SnackBarType.error,
        );
        return;
      }

      final compressed = await _compressImage(originalFile);
      if (compressed == null) {
        customSnackBar(
          text: 'Could not process the selected image.',
          type: SnackBarType.error,
        );
        return;
      }

      if (await compressed.length() > _maxImageBytes) {
        customSnackBar(
          text: 'Image is still over 5 MB after compression.',
          type: SnackBarType.error,
        );
        return;
      }

      pendingLocalImage.value = compressed;
    } catch (_) {
      customSnackBar(text: 'Failed to pick image.', type: SnackBarType.error);
    } finally {
      isImageBusy.value = false;
    }
  }

  Future<File?> _compressImage(File source) async {
    final dir = await getTemporaryDirectory();
    final target =
        '${dir.path}/finance_bill_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final result = await FlutterImageCompress.compressAndGetFile(
      source.absolute.path,
      target,
      minWidth: _compressLongestSide,
      minHeight: _compressLongestSide,
      quality: _compressJpegQuality,
      format: CompressFormat.jpeg,
      keepExif: false,
    );
    return result == null ? null : File(result.path);
  }

  void removeImage() {
    pendingLocalImage.value = null;
    if ((remoteImageUrl.value ?? '').isNotEmpty) {
      _markedRemoteBillForDeletion = true;
    }
    remoteImageUrl.value = null;
  }

  Future<String?> _uploadPendingImage(String itemId) async {
    final file = pendingLocalImage.value;
    if (file == null) return null;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;

    final ref = _storage.ref().child(
      'users/$uid/financeItems/$itemId/${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  Future<void> _deleteRemoteImage(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {
      // Non-fatal: orphaned object can be cleaned up later.
    }
  }

  Future<void> saveItem() async {
    if (selectedGroup.value == null) {
      isGroupError.value = true;
    }

    if (!formKey.currentState!.validate() || selectedGroup.value == null) {
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      isLoading.value = true;

      final now = DateTime.now();
      final group = selectedGroup.value!;
      final note = noteController.text.trim();

      if (isEditMode) {
        final existing = _editingItem!;

        String? finalBillUrl = remoteImageUrl.value;
        if (pendingLocalImage.value != null) {
          finalBillUrl = await _uploadPendingImage(existing.id);
        }

        final amount = double.tryParse(amountController.text.trim()) ?? 0;
        final ruleId = await _syncRecurringRule(
          uid: uid,
          group: group,
          amount: amount,
          note: note.isEmpty ? null : note,
          existingRuleId: existing.recurringRuleId,
        );

        final item = FinanceItemModel(
          id: existing.id,
          itemCode: existing.itemCode,
          type: type.value,
          groupId: group.id,
          groupCode: group.groupCode,
          groupName: group.name,
          currency: group.currency,
          amount: amount,
          note: note.isEmpty ? null : note,
          noteLowercase: note.toLowerCase(),
          date: date.value,
          isRecurring: isRecurring.value,
          recurringFrequency: isRecurring.value
              ? recurringFrequency.value
              : null,
          recurringRuleId: ruleId,
          billUrl: finalBillUrl,
          isActive: existing.isActive,
          createdAt: existing.createdAt,
          updatedAt: now,
        );

        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(uid)
            .collection('financeItems')
            .doc(existing.id)
            .update(item.toMap());

        // Best-effort cleanup of the replaced/removed bill image.
        final oldUrl = _previousRemoteBillUrl;
        final replacedOrRemoved =
            oldUrl != null &&
            oldUrl.isNotEmpty &&
            (_markedRemoteBillForDeletion || oldUrl != finalBillUrl);
        if (replacedOrRemoved) {
          unawaited(_deleteRemoteImage(oldUrl));
        }

        Get.back(result: true);
        customSnackBar(text: 'Item updated successfully');

        Get.find<DataChangeService>().notifyDataChanged();
        return;
      }

      // Pre-allocate the doc id so the Storage path can include it.
      final newDocRef = _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .collection('financeItems')
          .doc();

      String? billUrl;
      if (pendingLocalImage.value != null) {
        billUrl = await _uploadPendingImage(newDocRef.id);
      }

      final amount = double.tryParse(amountController.text.trim()) ?? 0;
      final ruleId = await _syncRecurringRule(
        uid: uid,
        group: group,
        amount: amount,
        note: note.isEmpty ? null : note,
      );

      final item = FinanceItemModel(
        id: '',
        itemCode: itemCode,
        type: type.value,
        groupId: group.id,
        groupCode: group.groupCode,
        groupName: group.name,
        currency: group.currency,
        amount: amount,
        note: note.isEmpty ? null : note,
        noteLowercase: note.toLowerCase(),
        date: date.value,
        isRecurring: isRecurring.value,
        recurringFrequency: isRecurring.value ? recurringFrequency.value : null,
        recurringRuleId: ruleId,
        billUrl: billUrl,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      await newDocRef.set(item.toMap());

      Get.back(result: true);
      customSnackBar(text: 'Item added successfully');

      Get.find<DataChangeService>().notifyDataChanged();
    } catch (_) {
      customSnackBar(
        text: isEditMode
            ? 'Failed to update item. Please try again.'
            : 'Failed to add item. Please try again.',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
