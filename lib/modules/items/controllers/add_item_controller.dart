import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/services/data_change_service.dart';
import '../../groups/models/group_model.dart';
import '../models/item_model.dart';

class AddItemController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _picker = ImagePicker();
  ItemModel? _editingItem;
  String? _prefillGroupId;

  // ── Image upload tuning ──────────────────────────────────────
  static const int _maxImageBytes = 5 * 1024 * 1024; // 5 MB
  // Reject huge originals before spending time on compression.
  static const int _maxOriginalBytes = 25 * 1024 * 1024;
  static const int _compressLongestSide = 1024;
  static const int _compressJpegQuality = 80;

  // ── Form ─────────────────────────────────────────────────────
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final nameFocus = FocusNode();

  // ── Limit (on create, also seeds the starting quantity; on edit,
  // only the limit itself is updated — quantity is left untouched) ──
  final limitController = TextEditingController(text: '0');

  // ── State ────────────────────────────────────────────────────
  final isLoading = false.obs;
  final isFetchingGroups = false.obs;

  // ── Groups dropdown ──────────────────────────────────────────
  final groups = <GroupModel>[].obs;
  final selectedGroup = Rxn<GroupModel>();
  final isGroupError = false.obs;

  // ── Unit dropdown ─────────────────────────────────────────────
  final selectedUnit = 'pcs'.obs;

  // ── Image upload state ───────────────────────────────────────
  final pendingLocalImage = Rxn<File>();
  final remoteImageUrl = RxnString();
  final isImageBusy = false.obs;
  // True when the user removed an existing remote image during this edit
  // session — used so saveItem() also deletes the old object from Storage.
  bool _markedRemoteImageForDeletion = false;
  String? _previousRemoteImageUrl;

  static const Map<String, String> unitLabels = {
    'pcs': 'Pcs (Pieces)',
    'kg': 'Kg (Kilograms)',
    'g': 'g (Grams)',
    'l': 'L (Liters)',
    'ml': 'mL (Milliliters)',
    'box': 'Box',
    'pack': 'Pack',
    'dozen': 'Dozen',
    'bottle': 'Bottle',
    'cup': 'Cup',
  };

  // ── Generated values ─────────────────────────────────────────
  late String itemCode;
  final qrData = ''.obs;

  bool get isEditMode => _editingItem != null;
  String get pageTitle => isEditMode ? 'Edit Item' : 'Add Item';
  String get submitButtonLabel => isEditMode ? 'Update Item' : 'Save Item';

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    if (args is ItemModel) {
      _editingItem = args;
      itemCode = args.itemCode;
      qrData.value = args.qrCode;
      nameController.text = args.name;
      selectedUnit.value = args.unit;
      limitController.text = '${args.lowStockLimit}';
      remoteImageUrl.value = args.imageUrl;
      _previousRemoteImageUrl = args.imageUrl;
    } else if (args is Map<String, dynamic>) {
      _prefillGroupId = args['groupId']?.toString();
      itemCode = _generateItemCode();
      qrData.value = itemCode;
    } else {
      itemCode = _generateItemCode();
      qrData.value = itemCode;
    }

    _fetchGroups();
  }

  @override
  void onClose() {
    nameController.dispose();
    nameFocus.dispose();
    limitController.dispose();
    super.onClose();
  }

  void incrementLimit() {
    final current = int.tryParse(limitController.text) ?? 0;
    limitController.text = '${current + 1}';
  }

  void decrementLimit() {
    final current = int.tryParse(limitController.text) ?? 0;
    if (current <= 0) return;
    limitController.text = '${current - 1}';
  }

  // ── Generates "ITEM-XXXX" style code ─────────────────────────
  String _generateItemCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rng = Random();
    final digits = List.generate(4, (_) => rng.nextInt(10)).join();
    final letters = List.generate(
      4,
      (_) => chars[rng.nextInt(chars.length)],
    ).join();
    return 'ITEM-$digits-$letters';
  }

  void regenerateQrCode() {
    final rng = Random();
    final suffix = List.generate(6, (_) => rng.nextInt(10)).join();
    qrData.value = '${itemCode}_$suffix';
  }

  Future<void> shareQrCode() async {
    try {
      final data = qrData.value.isNotEmpty ? qrData.value : itemCode;
      final productName = nameController.text.trim().isEmpty
          ? '-'
          : nameController.text.trim();
      final groupName = (selectedGroup.value?.name ?? '').trim().isEmpty
          ? '-'
          : selectedGroup.value!.name.trim();

      const canvasWidth = 1080.0;
      const canvasHeight = 1260.0;
      const qrSize = 860.0;
      const qrTop = 120.0;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, canvasWidth, canvasHeight),
        Paint()..color = Colors.white,
      );

      final painter = QrPainter(
        data: data,
        version: QrVersions.auto,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Colors.black,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Colors.black,
        ),
      );

      final qrLeft = (canvasWidth - qrSize) / 2;
      canvas.save();
      canvas.translate(qrLeft, qrTop);
      painter.paint(canvas, const Size(qrSize, qrSize));
      canvas.restore();

      _drawCenteredText(
        canvas: canvas,
        text: productName,
        top: qrTop + qrSize + 28,
        width: canvasWidth,
        style: const TextStyle(
          fontSize: 68,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      );

      _drawCenteredText(
        canvas: canvas,
        text: 'Group: $groupName',
        top: qrTop + qrSize + 124,
        width: canvasWidth,
        style: const TextStyle(
          fontSize: 52,
          fontWeight: FontWeight.w500,
          color: Color(0xFF4B5563),
        ),
      );

      final image = await recorder.endRecording().toImage(
        canvasWidth.toInt(),
        canvasHeight.toInt(),
      );
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        customSnackBar(
          text: 'Failed to generate QR image',
          type: SnackBarType.error,
        );
        return;
      }

      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/qr_${itemCode}_${DateTime.now().millisecondsSinceEpoch}.png',
      );

      await file.writeAsBytes(Uint8List.fromList(pngBytes));

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Product: $productName\nGroup: $groupName\nCode: $itemCode',
          subject: 'QR Code - $itemCode',
          sharePositionOrigin: Rect.fromLTWH(0, 0, 100, 100),
        ),
      );
    } catch (e) {
      print(e);
      customSnackBar(text: 'Unable to share QR code', type: SnackBarType.error);
    }
  }

  void _drawCenteredText({
    required Canvas canvas,
    required String text,
    required double top,
    required double width,
    required TextStyle style,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 1,
      ellipsis: '...',
    )..layout(maxWidth: width - 64);

    final left = (width - textPainter.width) / 2;
    textPainter.paint(canvas, Offset(left, top));
  }

  // ── Fetch user's groups for dropdown ─────────────────────────
  Future<void> _fetchGroups() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      isFetchingGroups.value = true;
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .collection(AppConstants.groupsCollection)
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .get();

      groups.assignAll(
        snapshot.docs.map((d) => GroupModel.fromMap(d.id, d.data())).toList(),
      );

      if (isEditMode) {
        final matchedGroup = groups.firstWhereOrNull(
          (group) => group.id == _editingItem!.groupId,
        );
        selectedGroup.value = matchedGroup;
      } else if ((_prefillGroupId ?? '').isNotEmpty) {
        selectedGroup.value = groups.firstWhereOrNull(
          (group) => group.id == _prefillGroupId,
        );
      }
    } catch (_) {
      customSnackBar(text: 'Failed to load groups.', type: SnackBarType.error);
    } finally {
      isFetchingGroups.value = false;
    }
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Item name is required';
    if (value.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  void onGroupChanged(GroupModel? group) {
    selectedGroup.value = group;
    if (group != null) isGroupError.value = false;
  }

  // ── Image: pick + compress (no upload yet) ───────────────────
  Future<void> pickImageFromGallery() => _pickImage(ImageSource.gallery);
  Future<void> pickImageFromCamera() => _pickImage(ImageSource.camera);

  Future<void> _pickImage(ImageSource source) async {
    if (isImageBusy.value) return;
    try {
      final picked = await _picker.pickImage(
        source: source,
        // image_picker pre-downscale; flutter_image_compress does the heavy
        // lifting after this, but capping here saves memory on the picker
        // side for monster photos.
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
        '${dir.path}/item_${DateTime.now().millisecondsSinceEpoch}.jpg';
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
      _markedRemoteImageForDeletion = true;
    }
    remoteImageUrl.value = null;
  }

  Future<String?> _uploadPendingImage(String itemId) async {
    final file = pendingLocalImage.value;
    if (file == null) return null;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;

    final ref = _storage.ref().child(
      'users/$uid/items/$itemId/${DateTime.now().millisecondsSinceEpoch}.jpg',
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
    // Validate group separately (not a FormField)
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
      final name = nameController.text.trim();
      final limitValue = int.tryParse(limitController.text.trim()) ?? 0;

      if (isEditMode) {
        final existing = _editingItem!;

        String? finalImageUrl = remoteImageUrl.value;
        if (pendingLocalImage.value != null) {
          finalImageUrl = await _uploadPendingImage(existing.id);
        }

        final item = ItemModel(
          id: existing.id,
          itemCode: existing.itemCode,
          name: name,
          category: group.name,
          nameLowercase: name.toLowerCase(),
          groupId: group.id,
          groupCode: group.groupCode,
          currentStock: existing.currentStock,
          lowStockLimit: limitValue,
          isLowStock: existing.currentStock < limitValue,
          unit: selectedUnit.value,
          qrCode: qrData.value,
          imageUrl: finalImageUrl,
          isActive: existing.isActive,
          createdAt: existing.createdAt,
          updatedAt: now,
        );

        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(uid)
            .collection(AppConstants.itemsCollection)
            .doc(existing.id)
            .update(item.toMap());

        // Best-effort cleanup of the replaced/removed remote object.
        final oldUrl = _previousRemoteImageUrl;
        final replacedOrRemoved =
            oldUrl != null &&
            oldUrl.isNotEmpty &&
            (_markedRemoteImageForDeletion || oldUrl != finalImageUrl);
        if (replacedOrRemoved) {
          unawaited(_deleteRemoteImage(oldUrl));
        }

        Get.back(result: true);
        customSnackBar(text: 'Item updated successfully');

        // Notify listeners that data has changed
        Get.find<DataChangeService>().notifyDataChanged();
        return;
      }

      // Pre-allocate the doc id so the Storage path can include it.
      final newDocRef = _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .collection(AppConstants.itemsCollection)
          .doc();

      String? newImageUrl;
      if (pendingLocalImage.value != null) {
        newImageUrl = await _uploadPendingImage(newDocRef.id);
      }

      final item = ItemModel(
        id: '',
        itemCode: itemCode,
        name: name,
        category: group.name,
        nameLowercase: name.toLowerCase(),
        groupId: group.id,
        groupCode: group.groupCode,
        currentStock: limitValue,
        lowStockLimit: limitValue,
        isLowStock: false,
        unit: selectedUnit.value,
        qrCode: qrData.value,
        imageUrl: newImageUrl,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      await newDocRef.set(item.toMap());

      Get.back(result: true);
      customSnackBar(text: 'Item added successfully');

      // Notify listeners that data has changed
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
