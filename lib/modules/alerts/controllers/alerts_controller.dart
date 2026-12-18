import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../api/grocery_api.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../items/models/item_model.dart';
import '../../../shared/services/family_service.dart';

class AlertsController extends GetxController with LiveRefresh {
  final _api = GroceryApi();
  static const int _alertsPageSize = 10;

  final allAlertItems = <ItemModel>[].obs;
  final isAlertsLoading = false.obs;
  final isAlertsLoadingMore = false.obs;
  final alertsHasMore = true.obs;

  int _alertsOffset = 0;
  int _load = 0; // a late answer from an older load is dropped

  @override
  void onInit() {
    super.onInit();
    fetchAllLowStockAlerts(refresh: true);
    listenForChanges();
  }

  @override
  Future<void> reloadQuietly() => fetchAllLowStockAlerts(refresh: true, quiet: true);

  Future<void> fetchAllLowStockAlerts({bool refresh = true, bool quiet = false}) async {
    if (!refresh && isAlertsLoading.value) return;
    final load = refresh ? ++_load : _load;
    try {
      if (refresh && (!quiet || allAlertItems.isEmpty)) isAlertsLoading.value = true;
      final offset = refresh ? 0 : _alertsOffset;
      final limit = refresh && quiet && allAlertItems.length > _alertsPageSize ? allAlertItems.length : _alertsPageSize;
      // Items to buy across every group, by name (each comes with its group's name).
      final fetched = await _api.items(lowStockOnly: true, offset: offset, limit: limit);
      if (load != _load) return;
      if (refresh) {
        allAlertItems.assignAll(fetched);
      } else {
        final shown = {for (final i in allAlertItems) i.id};
        allAlertItems.addAll(fetched.where((i) => !shown.contains(i.id)));
      }
      _alertsOffset = offset + fetched.length;
      alertsHasMore.value = fetched.length == limit;
    } catch (e) {
      if (!quiet && load == _load) customSnackBar(text: 'Failed to load alert items.', type: SnackBarType.error);
    } finally {
      if (load == _load) isAlertsLoading.value = false;
      if (!refresh) isAlertsLoadingMore.value = false;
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
      if (result == true) fetchAllLowStockAlerts(quiet: true);
    });
  }
}
