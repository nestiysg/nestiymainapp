import 'dart:async';

import 'package:get/get.dart';

import '../../api/api_client.dart';
import '../../modules/auth/services/auth_service.dart';
import '../../shared/widgets/custom_snackbar.dart';

/// Admin: the nestiy.com accounts (website, Smart Office and this app share
/// them), from the website's api/admin.php.
class UserDirectoryController extends GetxController {
  ApiClient get _api => Get.find<ApiClient>();

  final users = <Map<String, dynamic>>[].obs;
  final totalUsers = 0.obs;
  final isLoading = false.obs;
  final hasMore = true.obs;
  final searchQuery = ''.obs;
  static const int pageSize = 20;
  Timer? _searchDebounce;

  // admin.php returns every account at once; the list shows them a page at a time.
  List<Map<String, dynamic>> _all = [];
  bool _loaded = false;

  String? get currentUserId => Get.find<AuthService>().user.value?.id.toString();

  bool isCurrentUser(String uid) => uid.isNotEmpty && uid == currentUserId;

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    super.onClose();
  }

  Future<void> fetchTotalUsers() => _load();

  Future<void> _load() async {
    final res = await _api.get('admin', 'users');
    _all = ((res['users'] as List?) ?? const [])
        .map((e) {
          final u = (e as Map).cast<String, dynamic>();
          return {...u, 'id': u['id'].toString()};
        })
        .toList();
    totalUsers.value = _all.length;
    _loaded = true;
  }

  List<Map<String, dynamic>> get _matching {
    final q = searchQuery.value;
    if (q.isEmpty) return _all;
    return _all
        .where((u) =>
            (u['email'] ?? '').toString().toLowerCase().startsWith(q) ||
            (u['name'] ?? '').toString().toLowerCase().contains(q))
        .toList();
  }

  Future<void> fetchUsers({bool refresh = false}) async {
    if (refresh) {
      users.clear();
      hasMore.value = true;
    }
    if (isLoading.value || !hasMore.value) return;
    isLoading.value = true;

    try {
      if (refresh || !_loaded) await _load();
      final matching = _matching;
      final next = matching.skip(users.length).take(pageSize).toList();
      users.addAll(next);
      hasMore.value = users.length < matching.length;
    } catch (e) {
      if (users.isEmpty) hasMore.value = false;
      if (e is ApiException) customSnackBar(text: e.message, type: SnackBarType.error);
    } finally {
      isLoading.value = false;
    }
  }

  void search(String query) {
    final normalized = query.trim().toLowerCase();
    if (searchQuery.value == normalized) return;

    searchQuery.value = normalized;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      users.clear();
      hasMore.value = true;
      fetchUsers();
    });
  }

  /// Removes the account and everything saved in it (website too).
  Future<bool> deleteUser(String uid) async {
    if (uid.isEmpty) return false;
    if (isCurrentUser(uid)) {
      customSnackBar(
        text: 'You cannot delete your own account from this screen.',
        type: SnackBarType.error,
      );
      return false;
    }

    try {
      await _api.post('admin', 'delete_user', {'userId': int.parse(uid)});
      _all.removeWhere((u) => u['id'] == uid);
      totalUsers.value = _all.length;
      customSnackBar(text: 'User account deleted successfully.');
      return true;
    } on ApiException catch (e) {
      customSnackBar(text: e.message, type: SnackBarType.error);
      return false;
    } catch (_) {
      customSnackBar(
        text: 'Failed to delete user account.',
        type: SnackBarType.error,
      );
      return false;
    }
  }

  Future<void> makeUserAdmin(String uid) => _setRole(uid, 'admin');

  Future<void> removeUserAdmin(String uid) async {
    if (isCurrentUser(uid)) return;
    await _setRole(uid, 'user');
  }

  Future<void> _setRole(String uid, String role) async {
    if (uid.isEmpty) return;
    try {
      await _api.post('admin', 'set_role', {'userId': int.parse(uid), 'role': role});
    } on ApiException catch (e) {
      customSnackBar(text: e.message, type: SnackBarType.error);
      return;
    }

    for (final list in [_all, users]) {
      final index = list.indexWhere((u) => u['id'] == uid);
      if (index != -1) list[index] = {...list[index], 'role': role, 'isAdmin': role == 'admin'};
    }
  }
}
