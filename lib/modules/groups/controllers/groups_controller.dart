import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/grocery_api.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../modules/home/controllers/nav_controller.dart';
import '../models/group_model.dart';

class GroupsController extends GetxController {
  final _api = GroceryApi();

  // ── State ────────────────────────────────────────────────────
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final groups = <GroupModel>[].obs;
  final searchQuery = ''.obs;
  final loadingGroupIds = <String, bool>{}.obs;

  // ── Pagination ───────────────────────────────────────────────
  static const int _pageSize = 15;
  int _offset = 0;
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
    _offset = 0;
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

  /// Groups with their item and low-stock counts (nestiy.com works them out).
  Future<void> fetchGroups({bool loadMore = false}) async {
    if (loadMore && (!_hasMore || isLoadingMore.value)) return;

    try {
      loadMore ? isLoadingMore.value = true : isLoading.value = true;
      if (!loadMore) _resetPagination();

      final fetched = await _api.groups(
        q: searchQuery.value.trim().toLowerCase(),
        offset: _offset,
        limit: _pageSize,
      );

      loadMore ? groups.addAll(fetched) : groups.assignAll(fetched);
      _offset += fetched.length;
      _hasMore = fetched.length == _pageSize;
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

  Future<void> deleteGroup(String groupId) async {
    try {
      // nestiy.com removes the group's items (and their photos) with it.
      await _api.deleteGroup(groupId);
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
