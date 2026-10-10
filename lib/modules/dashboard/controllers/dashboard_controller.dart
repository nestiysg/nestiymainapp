import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../items/models/item_model.dart';
import '../../../modules/home/controllers/nav_controller.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';

class DashboardController extends GetxController {
  final _firestore = FirebaseFirestore.instance;

  final isLoading = false.obs;
  final lowStockCount = 0.obs;
  final lowStockItems = <ItemModel>[].obs;
  final totalItemsCount = 0.obs;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _itemsRef =>
      _firestore.collection('users').doc(_uid).collection('items');

  CollectionReference<Map<String, dynamic>> get _groupsRef =>
      _firestore.collection('users').doc(_uid).collection('groups');

  late final Worker _navWorker;
  late final Worker _dataChangeWorker;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _groupsSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _itemsSubscription;
  Timer? _refreshDebounce;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
    _attachRealtimeListeners();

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
    _groupsSubscription?.cancel();
    _itemsSubscription?.cancel();
    _refreshDebounce?.cancel();
    super.onClose();
  }

  void _attachRealtimeListeners() {
    if (_uid == null) return;

    _groupsSubscription = _groupsRef
        .where('isActive', isEqualTo: true)
        .limit(1)
        .snapshots()
        .listen((_) => _scheduleRefresh());

    _itemsSubscription = _itemsRef
        .where('isActive', isEqualTo: true)
        .limit(1)
        .snapshots()
        .listen((_) => _scheduleRefresh());
  }

  void _scheduleRefresh() {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(const Duration(milliseconds: 500), () {
      fetchDashboardData();
    });
  }

  Future<void> fetchDashboardData() async {
    try {
      isLoading.value = true;
      await Future.wait([_fetchLowStockItems(), _fetchGroceryTotals()]);
    } catch (e) {
      customSnackBar(
        text: 'Failed to load dashboard: $e',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchLowStockItems() async {
    try {
      final countFuture = _itemsRef
          .where('isActive', isEqualTo: true)
          .where('isLowStock', isEqualTo: true)
          .count()
          .get();

      final previewFuture = _itemsRef
          .where('isActive', isEqualTo: true)
          .where('isLowStock', isEqualTo: true)
          .limit(4)
          .get();

      final results = await Future.wait([countFuture, previewFuture]);
      final aggregate = results[0] as AggregateQuerySnapshot;
      final snapshot = results[1] as QuerySnapshot<Map<String, dynamic>>;

      lowStockCount.value = aggregate.count ?? 0;

      final items = snapshot.docs
          .map((doc) => ItemModel.fromMap(doc.id, doc.data()))
          .toList();

      final groupIds = items.map((item) => item.groupId).toSet().toList();
      final groupDocs = await Future.wait(
        groupIds.map((groupId) async {
          try {
            final doc = await _groupsRef.doc(groupId).get();
            return MapEntry(groupId, doc.data()?['name'] as String?);
          } catch (_) {
            return MapEntry(groupId, null);
          }
        }),
      );

      final groupNameMap = {
        for (final entry in groupDocs) entry.key: entry.value,
      };

      final hydratedItems = items
          .map(
            (item) => item.copyWith(
              groupName: groupNameMap[item.groupId] ?? item.groupCode,
            ),
          )
          .toList();

      lowStockItems.assignAll(hydratedItems);
    } catch (e) {
      // Silent fail - not critical
    }
  }

  Future<void> _fetchGroceryTotals() async {
    try {
      final aggregate = await _itemsRef
          .where('isActive', isEqualTo: true)
          .count()
          .get();
      totalItemsCount.value = aggregate.count ?? 0;
    } catch (e) {
      // Silent fail - not critical
    }
  }
}
