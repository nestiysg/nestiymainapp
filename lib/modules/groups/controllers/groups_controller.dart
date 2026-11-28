import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/grocery_api.dart';
import '../../../shared/services/data_change_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../modules/home/controllers/nav_controller.dart';
import '../models/group_model.dart';

class GroupsController extends GetxController with LiveRefresh {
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
  // Each new load gets a number; an older answer arriving late is dropped, so lists never double.
  int _load = 0;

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
    listenForChanges();

    // Up to date whenever the tab is opened
    try {
      final navController = Get.find<NavController>();
      ever(navController.currentIndex, (index) {
        if (index == 1) reloadQuietly();
      });
    } catch (_) {
      // NavController might not be available in all contexts
    }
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
    // (pull-to-refresh also scrolls: never load more while a fresh load is on its way)
    if (atBottom && !isLoading.value && !isLoadingMore.value && _hasMore) {
      fetchGroups(loadMore: true);
    }
  }

  @override
  Future<void> reloadQuietly() => fetchGroups(quiet: true);

  /// Groups with their item and low-stock counts (nestiy.com works them out). A fresh load
  /// replaces the list (quiet: no spinner, as many groups as are shown now); loadMore adds the
  /// next page, skipping any group already shown.
  Future<void> fetchGroups({bool loadMore = false, bool quiet = false}) async {
    if (loadMore && (!_hasMore || isLoadingMore.value || isLoading.value)) {
      return;
    }
    final load = loadMore ? _load : ++_load;
    try {
      if (loadMore) {
        isLoadingMore.value = true;
      } else if (!quiet || groups.isEmpty) {
        isLoading.value = true;
      }
      final offset = loadMore ? _offset : 0;
      final limit = loadMore
          ? _pageSize
          : (groups.length > _pageSize && quiet ? groups.length : _pageSize);
      final fetched = await _api.groups(
        q: searchQuery.value.trim().toLowerCase(),
        offset: offset,
        limit: limit,
      );
      if (load != _load) return; // a newer load started meanwhile
      if (loadMore) {
        final shown = {for (final g in groups) g.id};
        groups.addAll(fetched.where((g) => !shown.contains(g.id)));
      } else {
        groups.assignAll(fetched);
      }
      _offset = offset + fetched.length;
      _hasMore = fetched.length == limit;
    } catch (e) {
      if (!quiet && load == _load) {
        customSnackBar(
          text: 'Failed to load groups. Please try again.',
          type: SnackBarType.error,
        );
      }
    } finally {
      if (load == _load) isLoading.value = false;
      if (loadMore) isLoadingMore.value = false;
    }
  }

  Future<void> deleteGroup(String groupId) async {
    try {
      // nestiy.com removes the group's items (and their photos) with it.
      await _api.deleteGroup(groupId);
      groups.removeWhere((g) => g.id == groupId);
      Get.find<DataChangeService>().notifyDataChanged();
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
