import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../api/grocery_api.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/services/data_change_service.dart';
import '../../items/models/item_model.dart';
import '../../../shared/services/family_service.dart';

class ScanResultController extends GetxController {
  final _api = GroceryApi();

  final isLoading = false.obs;
  var isInitializing = true;
  var hasScannedItem = false;
  var isFromNotification = false;

  late ItemModel scannedItem;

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
        final item = await _api.item(id: itemId);
        if (item != null) return item;
      }
      if (qrCode != null) return await _api.item(code: qrCode);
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

  /// Available or not (the only stock state in the app).
  Future<void> setAvailable(bool available) async {
    if (!hasScannedItem) return;
    isLoading.value = true;
    try {
      final saved = await _api.setAvailable(scannedItem, available, canEdit: Get.find<FamilyService>().canEdit);
      scannedItem = saved.copyWith(groupName: scannedItem.groupName);
      update();
      customSnackBar(text: available ? '${scannedItem.name} is available.' : '${scannedItem.name} is on your shopping list.');
      Get.find<DataChangeService>().notifyDataChanged();
    } catch (_) {
      customSnackBar(text: 'Failed to update the item.', type: SnackBarType.error);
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

    try {
      final item = await _api.item(id: scannedItem.id);
      if (item == null) return;
      scannedItem = item;
      update();
    } catch (_) {
      // Keep current UI state if refresh fails.
    }
  }

  // nestiy.com sends each item with its group's name.
  Future<void> _hydrateGroupNameIfMissing() async {}

  void done() {
    Get.offNamedUntil(Routes.HOME, (route) => false);
  }
}
