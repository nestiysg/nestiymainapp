import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../items/models/item_model.dart';

class ScanController extends GetxController {
  final _firestore = FirebaseFirestore.instance;

  final isLoading = false.obs;
  final scannedCode = RxnString();
  final isFlashOn = false.obs;

  final scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    returnImage: false,
  );

  bool _isHandlingScan = false;
  final Map<String, DateTime> _scannedCodes = {};
  static const _cooldownDuration = Duration(seconds: 3);

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _itemsRef => _firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection(AppConstants.itemsCollection);

  @override
  void onClose() {
    scannerController.dispose();
    super.onClose();
  }

  Future<void> onDetect(BarcodeCapture capture) async {
    if (_isHandlingScan || capture.barcodes.isEmpty) return;

    final value = capture.barcodes.first.rawValue?.trim();
    if (value == null || value.isEmpty) return;

    // Check if code was recently scanned (cooldown)
    if (_isCodeOnCooldown(value)) return;

    _isHandlingScan = true;
    scannedCode.value = value;

    try {
      await scannerController.stop();
      await _handleScannedCode(value);
    } finally {
      _isHandlingScan = false;
    }
  }

  Future<void> _handleScannedCode(String code) async {
    if (_uid == null) {
      customSnackBar(text: 'Please login again.', type: SnackBarType.error);
      await scannerController.start();
      return;
    }

    isLoading.value = true;
    try {
      ItemModel? item = await _findItemByCode(code);
      item ??= await _findItemByQr(code);

      if (item == null) {
        customSnackBar(text: 'Product not found', type: SnackBarType.error);
        await scannerController.start();
        return;
      }

      await Get.toNamed(Routes.SCAN_RESULT, arguments: item);
      scannedCode.value = null;
      await scannerController.start();
    } catch (_) {
      customSnackBar(
        text: 'Failed to process scanned code',
        type: SnackBarType.error,
      );
      await scannerController.start();
    } finally {
      isLoading.value = false;
    }
  }

  Future<ItemModel?> _findItemByCode(String code) async {
    final snapshot = await _itemsRef
        .where('isActive', isEqualTo: true)
        .where('itemCode', isEqualTo: code)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return ItemModel.fromMap(
      snapshot.docs.first.id,
      snapshot.docs.first.data(),
    );
  }

  Future<ItemModel?> _findItemByQr(String code) async {
    final snapshot = await _itemsRef
        .where('isActive', isEqualTo: true)
        .where('qrCode', isEqualTo: code)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return ItemModel.fromMap(
      snapshot.docs.first.id,
      snapshot.docs.first.data(),
    );
  }

  Future<void> toggleFlash() async {
    await scannerController.toggleTorch();
    isFlashOn.value = !isFlashOn.value;
  }

  bool _isCodeOnCooldown(String code) {
    final lastScannedTime = _scannedCodes[code];
    if (lastScannedTime == null) {
      _scannedCodes[code] = DateTime.now();
      return false;
    }

    final timeSinceLastScan = DateTime.now().difference(lastScannedTime);
    if (timeSinceLastScan < _cooldownDuration) {
      return true;
    }

    _scannedCodes[code] = DateTime.now();
    return false;
  }

  void onCodeScanned(String code) {
    scannedCode.value = code;
  }

  void clearScan() {
    scannedCode.value = null;
  }
}
