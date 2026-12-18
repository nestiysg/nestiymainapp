import 'dart:async';

import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/grocery_api.dart';
import '../../items/models/item_model.dart';
import '../../../modules/home/controllers/nav_controller.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/services/family_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';

class DashboardController extends GetxController {
  final _api = GroceryApi();

  final isLoading = false.obs;
  final lowStockCount = 0.obs;
  final lowStockItems = <ItemModel>[].obs;
  final totalItemsCount = 0.obs;

  /// The last 30 days of the stocked share, for the graph (empty with an older website).
  final stockHistory = <StockDay>[].obs;

  late final Worker _navWorker;
  late final Worker _dataChangeWorker;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();

    // Refresh dashboard when tab is selected
    final navController = Get.find<NavController>();
    _navWorker = ever(navController.currentIndex, (index) {
      if (index == 0) {
        fetchDashboardData();
      }
    });

    // Refresh when data changes (items added/updated/deleted)
    final dataChangeService = Get.find<DataChangeService>();
    _dataChangeWorker = ever(dataChangeService.dataChanged, (_) {
      fetchDashboardData();
    });
  }

  @override
  void onClose() {
    _navWorker.dispose();
    _dataChangeWorker.dispose();
    super.onClose();
  }

  Future<void> fetchDashboardData() async {
    try {
      isLoading.value = true;
      // Joined, left or removed from a family elsewhere? The list to show may have changed.
      unawaited(Get.find<FamilyService>().refresh());
      final summary = await _api.summary();
      lowStockCount.value = summary.lowStockCount;
      totalItemsCount.value = summary.totalItems;
      lowStockItems.assignAll(summary.lowStock.take(4));
      try {
        stockHistory.assignAll(await _api.stockHistory());
      } catch (_) {
        stockHistory.clear(); // an older website: no graph, the rest still shows
      }
    } on ApiException catch (e) {
      customSnackBar(text: 'Failed to load dashboard: ${e.message}', type: SnackBarType.error);
    } catch (e) {
      customSnackBar(text: 'Failed to load dashboard: $e', type: SnackBarType.error);
    } finally {
      isLoading.value = false;
    }
  }
}
