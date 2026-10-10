import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../modules/home/controllers/nav_controller.dart';
import '../models/group_model.dart';

class GroupsController extends GetxController {
  final _firestore = FirebaseFirestore.instance;

  // ── State ────────────────────────────────────────────────────
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final groups = <GroupModel>[].obs;
  final searchQuery = ''.obs;
  final loadingGroupIds = <String, bool>{}.obs;

  // ── Pagination ───────────────────────────────────────────────
  static const int _pageSize = 15;
  DocumentSnapshot? _lastDoc;
  bool _hasMore = true;

  // ── Search debounce ──────────────────────────────────────────
  Timer? _debounce;

  // ── Controllers ──────────────────────────────────────────────
  final searchController = TextEditingController();
  final scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onSearchChanged);
    scrollController.addListener(_onScroll);
    fetchGroups();

    // Refresh groups when tab is selected
    try {
      final navController = Get.find<NavController>();
      ever(navController.currentIndex, (index) {
        if (index == 1) {
          _resetPagination();
          fetchGroups();
        }
      });
    } catch (_) {
      // NavController might not be available in all contexts
    }
  }

  void _resetPagination() {
    _lastDoc = null;
    _hasMore = true;
  }

  @override
  void onClose() {
    _debounce?.cancel();
    searchController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      searchQuery.value = searchController.text;
      fetchGroups();
    });
  }

  void _onScroll() {
    final atBottom =
        scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200;
    if (atBottom && !isLoadingMore.value && _hasMore) {
      fetchGroups(loadMore: true);
    }
  }

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _groupsRef => _firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection(AppConstants.groupsCollection);

  CollectionReference<Map<String, dynamic>> get _itemsRef => _firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection(AppConstants.itemsCollection);

  /// Fetch item count for a group using Firebase aggregate count
  Future<int> _fetchItemCount(String groupId) async {
    try {
      final aggregate = await _itemsRef
          .where('groupId', isEqualTo: groupId)
          .where('isActive', isEqualTo: true)
          .count()
          .get();
      return aggregate.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Fetch low stock count for a group using Firebase aggregate count
  Future<int> _fetchLowStockCount(String groupId) async {
    try {
      final aggregate = await _itemsRef
          .where('groupId', isEqualTo: groupId)
          .where('isActive', isEqualTo: true)
          .where('isLowStock', isEqualTo: true)
          .count()
          .get();
      return aggregate.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<void> fetchGroups({bool loadMore = false}) async {
    if (_uid == null) return;
    if (loadMore && (!_hasMore || isLoadingMore.value)) return;

    try {
      loadMore ? isLoadingMore.value = true : isLoading.value = true;

      if (!loadMore) {
        _lastDoc = null;
        _hasMore = true;
      }

      final q = searchQuery.value.trim().toLowerCase();
      Query<Map<String, dynamic>> query;

      if (q.isNotEmpty) {
        // Server-side prefix search on the stored nameLowercase field
        query = _groupsRef
            .where('isActive', isEqualTo: true)
            .where('nameLowercase', isGreaterThanOrEqualTo: q)
            .where('nameLowercase', isLessThanOrEqualTo: '$q\uf8ff')
            .orderBy('nameLowercase')
            .limit(_pageSize);
      } else {
        query = _groupsRef
            .where('isActive', isEqualTo: true)
            .orderBy('createdAt', descending: true)
            .limit(_pageSize);
      }

      if (loadMore && _lastDoc != null) {
        query = query.startAfterDocument(_lastDoc!);
      }

      final snapshot = await query.get();
      final fetched = snapshot.docs
          .map((doc) => GroupModel.fromMap(doc.id, doc.data()))
          .toList();

      loadMore ? groups.addAll(fetched) : groups.assignAll(fetched);

      // Fetch counts in background without blocking UI
      _fetchCountsInBackground(fetched);

      _hasMore = fetched.length == _pageSize;
      if (snapshot.docs.isNotEmpty) _lastDoc = snapshot.docs.last;
    } catch (e) {
      customSnackBar(
        text: 'Failed to load groups. Please try again.',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  /// Fetch counts for groups in background and update them as they load
  void _fetchCountsInBackground(List<GroupModel> groupsToLoad) {
    for (final group in groupsToLoad) {
      loadingGroupIds[group.id] = true;
      _fetchAndUpdateGroupCounts(group.id);
    }
  }

  /// Fetch and update counts for a single group
  Future<void> _fetchAndUpdateGroupCounts(String groupId) async {
    try {
      final itemCount = await _fetchItemCount(groupId);
      final lowStockCount = await _fetchLowStockCount(groupId);

      // Find and update the group in the list
      final index = groups.indexWhere((g) => g.id == groupId);
      if (index != -1) {
        final group = groups[index];
        groups[index] = GroupModel(
          id: group.id,
          groupCode: group.groupCode,
          name: group.name,
          totalItems: itemCount,
          lowStockCount: lowStockCount,
          isActive: group.isActive,
          createdAt: group.createdAt,
          updatedAt: group.updatedAt,
        );
      }
    } finally {
      loadingGroupIds.remove(groupId);
    }
  }

  Future<void> deleteGroup(String groupId) async {
    try {
      await _groupsRef.doc(groupId).delete();
      groups.removeWhere((g) => g.id == groupId);
      customSnackBar(
        text: 'Group deleted successfully.',
        type: SnackBarType.success,
      );
    } catch (e) {
      customSnackBar(text: 'Failed to delete group.', type: SnackBarType.error);
    }
  }

  @override
  Future<void> refresh() async {
    searchController.clear();
    searchQuery.value = '';
    loadingGroupIds.clear();
    await fetchGroups();
  }
}
