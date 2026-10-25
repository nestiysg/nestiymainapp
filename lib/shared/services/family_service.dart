import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:get/get.dart';

import '../../api/family_api.dart';
import '../../modules/auth/services/auth_service.dart';
import '../../routes/app_routes.dart';
import 'data_change_service.dart';

/// The person's place in a My Grocery family, and invitation links that open the app
/// (mygrocery://family/join?code=...). Members can only change quantities, so screens
/// check [canEdit] before offering other changes.
class FamilyService extends GetxService {
  final status = Rxn<FamilyStatus>();
  final _api = FamilyApi();
  final _links = AppLinks();
  StreamSubscription<Uri>? _linkSub;

  /// An invitation opened before signing in; it's offered once signed in.
  String? pendingCode;

  String get role => status.value?.role ?? 'none';
  bool get canEdit => status.value?.canEdit ?? true;
  bool get isMember => role == 'member';
  bool get inSomeoneElsesFamily => role == 'admin' || role == 'member';

  FamilyService init() {
    final auth = Get.find<AuthService>();
    auth.onSignIn(() async {
      await refresh();
      _offerPending();
    });
    auth.beforeSignOut(() async => status.value = null);
    if (auth.signedIn) unawaited(refresh());
    _links.getInitialLink().then(_handleLink, onError: (_) {});
    _linkSub = _links.uriLinkStream.listen(_handleLink, onError: (_) {});
    return this;
  }

  /// Also picks up changes made elsewhere (joined on another phone, removed by the owner).
  Future<void> refresh() async {
    try {
      setStatus(await _api.status());
    } catch (_) {
      // Keep what we had; screens show the server's message if a change is refused.
    }
  }

  /// After joining, leaving or being removed the grocery list changes completely.
  void setStatus(FamilyStatus value) {
    final before = status.value;
    status.value = value;
    final changedList = before != null && (before.role != value.role || before.owner?.id != value.owner?.id);
    if (changedList && Get.isRegistered<DataChangeService>()) Get.find<DataChangeService>().notifyDataChanged();
  }

  static String? codeFromLink(Uri? uri) {
    if (uri == null) return null;
    final isFamilyLink = (uri.scheme == 'mygrocery' && (uri.host == 'family' || uri.path.contains('join'))) ||
        uri.path.endsWith('/family.html');
    if (!isFamilyLink) return null;
    final code = (uri.queryParameters['code'] ?? '').toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    return code.length == 8 ? code : null;
  }

  void _handleLink(Uri? uri) {
    final code = codeFromLink(uri);
    if (code == null) return;
    pendingCode = code;
    if (Get.find<AuthService>().signedIn) _offerPending();
  }

  void _offerPending() {
    final code = pendingCode;
    if (code == null) return;
    pendingCode = null;
    // Let the home screen settle first.
    Future.delayed(const Duration(milliseconds: 600), () => Get.toNamed(Routes.FAMILY_JOIN, arguments: code));
  }

  @override
  void onClose() {
    _linkSub?.cancel();
    super.onClose();
  }
}
