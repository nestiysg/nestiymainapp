import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../api/photo_api.dart';
import '../../../api/api_client.dart';
import '../../../api/finance_api.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../finance/models/finance_group_model.dart';
import '../models/finance_item_model.dart';

class AddFinanceItemController extends GetxController {
  final _api = FinanceApi();
  final _picker = ImagePicker();

  FinanceItemModel? _editingItem;
  String? _prefillGroupId;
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
    try {
      isFetchingGroups.value = true;
      final fetched = await _api.groups();
      fetched.sort((a, b) => a.name.compareTo(b.name));
      groups.assignAll(fetched);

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
      debugPrint('Error fetching finance groups: $e');
      customSnackBar(text: 'Failed to load groups.', type: SnackBarType.error);
    } finally {
      isFetchingGroups.value = false;
    }
  }

  // The item's own isRecurring flag is a snapshot from when it was
  // generated/created — it doesn't update if the rule is later
  // stopped from the Recurring Rules page. Check the rule's actual
  // current state so the toggle doesn't show "on" (and silently
  // restart the rule on save) for something already turned off
  // elsewhere. nestiy.com lists only active rules.
  Future<void> _syncRecurringToggleWithRule(String ruleId) async {
    try {
      final rules = await _api.rules();
      isRecurring.value = rules.any((r) => r.id == ruleId);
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

  Future<String?> _uploadPendingImage() async {
    final file = pendingLocalImage.value;
    if (file == null) return null;
    return PhotoApi().upload(file, kind: 'bill');
  }

  // nestiy.com keeps the recurring rule in step with the transaction:
  // it starts, updates or stops the rule, fills in any repeats owed
  // since a backdated date, and removes a replaced bill photo.
  Future<void> saveItem() async {
    if (selectedGroup.value == null) {
      isGroupError.value = true;
    }

    if (!formKey.currentState!.validate() || selectedGroup.value == null) {
      return;
    }

    try {
      isLoading.value = true;

      final group = selectedGroup.value!;
      final note = noteController.text.trim();
      final amount = double.tryParse(amountController.text.trim()) ?? 0;

      final newPhotoId = await _uploadPendingImage();
      final photoId =
          newPhotoId ?? (_markedRemoteBillForDeletion ? '' : null);

      final existing = _editingItem;
      await _api.saveItem(
        id: existing?.id,
        itemCode: existing?.itemCode ?? itemCode,
        groupId: group.id,
        amount: amount,
        note: note.isEmpty ? null : note,
        date: date.value,
        isRecurring: isRecurring.value,
        recurringFrequency: isRecurring.value ? recurringFrequency.value : null,
        photoId: photoId,
      );

      Get.back(result: true);
      customSnackBar(
        text: existing != null
            ? 'Item updated successfully'
            : 'Item added successfully',
      );

      Get.find<DataChangeService>().notifyDataChanged();
    } on ApiException catch (e) {
      customSnackBar(text: e.message, type: SnackBarType.error);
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
