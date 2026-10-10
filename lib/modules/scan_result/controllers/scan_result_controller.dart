import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/services/data_change_service.dart';
import '../../items/models/item_model.dart';

class ScanResultController extends GetxController {
  final _firestore = FirebaseFirestore.instance;

  final isLoading = false.obs;
  var isInitializing = true;
  var hasScannedItem = false;
  var isFromNotification = false;

  late ItemModel scannedItem;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _itemsRef => _firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection(AppConstants.itemsCollection);

  CollectionReference<Map<String, dynamic>> get _groupsRef => _firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection(AppConstants.groupsCollection);

  @override
  void onInit() {
    super.onInit();
    _resolveScannedItem();
  }

  Future<void> _resolveScannedItem() async {
    final args = Get.arguments;

    if (args is ItemModel) {
      scannedItem = args;
      await _hydrateGroupNameIfMissing();
      hasScannedItem = true;
      isInitializing = false;
      update();
      return;
    }

    if (_uid == null) {
      isInitializing = false;
      update();
      return;
    }

    if (args is Map<String, dynamic>) {
      isFromNotification = args['source'] == 'notification';
      final item = await _loadItemFromPayload(args);
      if (item != null) {
        scannedItem = item;
        await _hydrateGroupNameIfMissing();
        hasScannedItem = true;
      }
    }

    isInitializing = false;
    update();
  }

  Future<ItemModel?> _loadItemFromPayload(Map<String, dynamic> payload) async {
    final itemId = _firstPayloadValue(payload, ['itemId', 'productId', 'id']);
    final qrCode = _firstPayloadValue(payload, ['qrCode', 'qr', 'code']);

    if (itemId == null && qrCode == null) return null;

    try {
      if (itemId != null) {
        final doc = await _itemsRef.doc(itemId).get();
        final data = doc.data();
        if (doc.exists && data != null) {
          return ItemModel.fromMap(doc.id, data);
        }
      }

      if (qrCode != null) {
        final query = await _itemsRef
            .where('qrCode', isEqualTo: qrCode)
            .limit(1)
            .get();
        if (query.docs.isNotEmpty) {
          final doc = query.docs.first;
          return ItemModel.fromMap(doc.id, doc.data());
        }
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  String? _firstPayloadValue(Map<String, dynamic> payload, List<String> keys) {
    for (final key in keys) {
      final value = payload[key];
      if (value == null) continue;
      final parsed = value.toString().trim();
      if (parsed.isNotEmpty) return parsed;
    }
    return null;
  }

  Future<void> updateQuantity(int newQuantity) async {
    if (!hasScannedItem) return;

    if (_uid == null) {
      customSnackBar(text: 'Please login again.', type: SnackBarType.error);
      return;
    }

    isLoading.value = true;
    try {
      final isNowLowStock = newQuantity < scannedItem.lowStockLimit;
      await _itemsRef.doc(scannedItem.id).update({
        'currentStock': newQuantity,
        'isLowStock': isNowLowStock,
      });
      scannedItem = scannedItem.copyWith(currentStock: newQuantity);
      update();
      customSnackBar(
        text: 'Quantity updated successfully',
        type: SnackBarType.success,
      );

      // Notify listeners that data has changed
      Get.find<DataChangeService>().notifyDataChanged();
    } catch (e) {
      customSnackBar(
        text: 'Failed to update quantity',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> editItem() async {
    if (!hasScannedItem) return;

    await Get.toNamed(Routes.ADD_ITEM, arguments: scannedItem);
    await _refreshScannedItem();
  }

  Future<void> _refreshScannedItem() async {
    if (!hasScannedItem) return;
    if (_uid == null) return;

    try {
      final doc = await _itemsRef.doc(scannedItem.id).get();
      if (!doc.exists) return;

      final data = doc.data();
      if (data == null) return;

      scannedItem = ItemModel.fromMap(doc.id, data);
      await _hydrateGroupNameIfMissing();
      update();
    } catch (_) {
      // Keep current UI state if refresh fails.
    }
  }

  Future<void> _hydrateGroupNameIfMissing() async {
    if (_uid == null) return;
    if (scannedItem.groupName != null &&
        scannedItem.groupName!.trim().isNotEmpty) {
      return;
    }

    try {
      final groupDoc = await _groupsRef.doc(scannedItem.groupId).get();
      final groupName = groupDoc.data()?['name'] as String?;
      if (groupName != null && groupName.trim().isNotEmpty) {
        scannedItem = scannedItem.copyWith(groupName: groupName.trim());
      }
    } catch (_) {
      // Keep fallback display values if group lookup fails.
    }
  }

  void done() {
    Get.offNamedUntil(Routes.HOME, (route) => false);
  }
}
