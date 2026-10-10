import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/constants/app_constants.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../items/models/item_model.dart';

class AlertsController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  static const int _alertsPageSize = 10;
  final Map<String, String> _groupNameCache = {};

  final allAlertItems = <ItemModel>[].obs;
  final isAlertsLoading = false.obs;
  final isAlertsLoadingMore = false.obs;
  final alertsHasMore = true.obs;

  DocumentSnapshot<Map<String, dynamic>>? _alertsLastDoc;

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
    fetchAllLowStockAlerts(refresh: true);
  }

  Future<void> fetchAllLowStockAlerts({bool refresh = true}) async {
    if (_uid == null) return;

    try {
      if (refresh) {
        isAlertsLoading.value = true;
        _alertsLastDoc = null;
        alertsHasMore.value = true;
        allAlertItems.clear();
      }

      Query<Map<String, dynamic>> query = _itemsRef
          .where('isActive', isEqualTo: true)
          .where('isLowStock', isEqualTo: true)
          .orderBy('nameLowercase')
          .limit(_alertsPageSize);

      if (_alertsLastDoc != null) {
        query = query.startAfterDocument(_alertsLastDoc!);
      }

      final snapshot = await query.get();
      var fetched = snapshot.docs
          .map((doc) => ItemModel.fromMap(doc.id, doc.data()))
          .toList();

      fetched = await _hydrateMissingCategories(fetched);

      if (refresh) {
        allAlertItems.assignAll(fetched);
      } else {
        allAlertItems.addAll(fetched);
      }

      if (snapshot.docs.isNotEmpty) {
        _alertsLastDoc = snapshot.docs.last;
      }
      alertsHasMore.value = fetched.length == _alertsPageSize;
    } catch (e) {
      print('Error fetching low stock alerts: $e');
      customSnackBar(
        text: 'Failed to load alert items.',
        type: SnackBarType.error,
      );
    } finally {
      isAlertsLoading.value = false;
      isAlertsLoadingMore.value = false;
    }
  }

  Future<List<ItemModel>> _hydrateMissingCategories(
    List<ItemModel> source,
  ) async {
    if (source.isEmpty) return source;

    final updated = <ItemModel>[];
    for (final item in source) {
      if ((item.category ?? '').trim().isNotEmpty) {
        updated.add(item);
        continue;
      }

      String? groupName = _groupNameCache[item.groupId];
      if (groupName == null || groupName.isEmpty) {
        try {
          final groupDoc = await _groupsRef.doc(item.groupId).get();
          groupName = groupDoc.data()?['name'] as String?;
          if (groupName != null && groupName.isNotEmpty) {
            _groupNameCache[item.groupId] = groupName;
          }
        } catch (_) {
          // Keep fallback below.
        }
      }

      updated.add(
        item.copyWith(
          groupName: groupName ?? item.groupName,
          category: groupName ?? item.groupCode,
        ),
      );
    }

    return updated;
  }

  Future<void> loadMoreAlertItems() async {
    if (!alertsHasMore.value || isAlertsLoadingMore.value) return;
    isAlertsLoadingMore.value = true;
    await fetchAllLowStockAlerts(refresh: false);
  }

  Future<void> updateItemQuantity({
    required ItemModel item,
    required int newQty,
  }) async {
    await _updateItemAmounts(item: item, currentStock: newQty);
  }

  Future<void> updateItemLimit({
    required ItemModel item,
    required int newLimit,
  }) async {
    await _updateItemAmounts(item: item, lowStockLimit: newLimit);
  }

  Future<void> _updateItemAmounts({
    required ItemModel item,
    int? currentStock,
    int? lowStockLimit,
  }) async {
    if (_uid == null) return;

    final nextQty = currentStock ?? item.currentStock;
    final nextLimit = lowStockLimit ?? item.lowStockLimit;

    if (nextQty < 0 || nextLimit < 0) {
      customSnackBar(
        text: 'Amount cannot be negative',
        type: SnackBarType.error,
      );
      return;
    }

    final nextIsLowStock = nextQty < nextLimit;
    final updatedAt = DateTime.now();

    try {
      await _itemsRef.doc(item.id).update({
        'currentStock': nextQty,
        'lowStockLimit': nextLimit,
        'isLowStock': nextIsLowStock,
        'updatedAt': Timestamp.fromDate(updatedAt),
      });

      _syncLocalAlertItem(
        itemId: item.id,
        currentStock: nextQty,
        lowStockLimit: nextLimit,
        isLowStock: nextIsLowStock,
        updatedAt: updatedAt,
      );

      // Notify listeners that data has changed
      Get.find<DataChangeService>().notifyDataChanged();
    } catch (_) {
      customSnackBar(
        text: 'Failed to update item. Please try again.',
        type: SnackBarType.error,
      );
    }
  }

  void _syncLocalAlertItem({
    required String itemId,
    required int currentStock,
    required int lowStockLimit,
    required bool isLowStock,
    required DateTime updatedAt,
  }) {
    final updatedAlerts = allAlertItems
        .map(
          (item) => item.id == itemId
              ? ItemModel(
                  id: item.id,
                  itemCode: item.itemCode,
                  name: item.name,
                  category: item.category,
                  nameLowercase: item.nameLowercase,
                  groupId: item.groupId,
                  groupCode: item.groupCode,
                  groupName: item.groupName,
                  currentStock: currentStock,
                  lowStockLimit: lowStockLimit,
                  isLowStock: isLowStock,
                  unit: item.unit,
                  qrCode: item.qrCode,
                  imageUrl: item.imageUrl,
                  isActive: item.isActive,
                  createdAt: item.createdAt,
                  updatedAt: updatedAt,
                )
              : item,
        )
        .where((item) => item.isLowStock)
        .toList();

    allAlertItems.assignAll(updatedAlerts);
  }

  void onItemCardTap(ItemModel item) {
    Get.toNamed(Routes.ADD_ITEM, arguments: item)?.then((result) {
      if (result == true) {
        fetchAllLowStockAlerts(refresh: true);
      }
    });
  }
}
