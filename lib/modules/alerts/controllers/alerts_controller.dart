import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../api/grocery_api.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../items/models/item_model.dart';
import '../../../shared/services/family_service.dart';

class AlertsController extends GetxController {
  final _api = GroceryApi();
  static const int _alertsPageSize = 10;

  final allAlertItems = <ItemModel>[].obs;
  final isAlertsLoading = false.obs;
  final isAlertsLoadingMore = false.obs;
  final alertsHasMore = true.obs;

  int _alertsOffset = 0;

  @override
  void onInit() {
    super.onInit();
    fetchAllLowStockAlerts(refresh: true);
  }

  Future<void> fetchAllLowStockAlerts({bool refresh = true}) async {
    try {
      if (refresh) {
        isAlertsLoading.value = true;
        _alertsOffset = 0;
        alertsHasMore.value = true;
        allAlertItems.clear();
      }

      // Low-stock items across every group, by name (each comes with its group's name).
      final fetched = await _api.items(lowStockOnly: true, offset: _alertsOffset, limit: _alertsPageSize);

      if (refresh) {
        allAlertItems.assignAll(fetched);
      } else {
        allAlertItems.addAll(fetched);
      }
      _alertsOffset += fetched.length;
      alertsHasMore.value = fetched.length == _alertsPageSize;
    } catch (e) {
      customSnackBar(text: 'Failed to load alert items.', type: SnackBarType.error);
    } finally {
      isAlertsLoading.value = false;
      isAlertsLoadingMore.value = false;
    }
  }

  Future<void> loadMoreAlertItems() async {
    if (!alertsHasMore.value || isAlertsLoadingMore.value) return;
    isAlertsLoadingMore.value = true;
    await fetchAllLowStockAlerts(refresh: false);
  }

  /// Available or not (the only stock state in the app).
  Future<void> setAvailable(ItemModel item, bool available) async {
    try {
      final saved = await _api.setAvailable(item, available, canEdit: Get.find<FamilyService>().canEdit);
      allAlertItems.assignAll([
        for (final i in allAlertItems)
          if (i.id != saved.id) i else if (saved.isNeeded) saved.copyWith(groupName: i.groupName, category: i.category),
      ]);
      Get.find<DataChangeService>().notifyDataChanged();
    } catch (_) {
      customSnackBar(text: 'Failed to update item. Please try again.', type: SnackBarType.error);
    }
  }

  void onItemCardTap(ItemModel item) {
    Get.toNamed(Routes.ADD_ITEM, arguments: item)?.then((result) {
      if (result == true) {
        fetchAllLowStockAlerts(refresh: true);
      }
    });
  }
}
