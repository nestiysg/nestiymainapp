import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../api/api_client.dart';
import '../../api/family_api.dart';
import '../../shared/services/family_service.dart';
import '../../shared/widgets/custom_snackbar.dart';
import '../membership/membership_notice.dart';

class FamilyController extends GetxController {
  final _api = FamilyApi();
  FamilyService get _family => Get.find<FamilyService>();

  final isLoading = false.obs;
  final isBusy = false.obs;

  Rxn<FamilyStatus> get status => _family.status;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = status.value == null;
    await _family.refresh();
    isLoading.value = false;
  }

  Future<void> _run(Future<FamilyStatus> Function() action, String done) async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      _family.setStatus(await action());
      if (done.isNotEmpty) customSnackBar(text: done);
    } on ApiException catch (e) {
      if (!showIfLimitReached(e)) customSnackBar(text: e.message, type: SnackBarType.error);
    } finally {
      isBusy.value = false;
    }
  }

  /// Makes a one-time invitation; the page then offers to share it.
  Future<FamilyInvite?> createInvite(String role) async {
    if (isBusy.value) return null;
    isBusy.value = true;
    try {
      return await _api.invite(role);
    } on ApiException catch (e) {
      if (!showIfLimitReached(e)) customSnackBar(text: e.message, type: SnackBarType.error);
      return null;
    } finally {
      isBusy.value = false;
    }
  }

  /// The phone's share sheet: WhatsApp, email, SMS, social apps, copy and more.
  /// [origin] is the Share button's place on screen: iOS needs it to open
  /// the sheet and does nothing without it.
  Future<void> share(FamilyInvite invite, {Rect? origin}) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: invite.message,
          subject: 'Join my family on My Grocery',
          sharePositionOrigin: origin ?? const Rect.fromLTWH(0, 0, 100, 100),
        ),
      );
    } catch (_) {
      // No share sheet: hand over the link so the invitation can still be sent.
      await Clipboard.setData(ClipboardData(text: invite.message));
      customSnackBar(text: 'Sharing isn’t available, so the invitation was copied. Paste it into any app.');
    }
  }

  Future<void> copyLink(FamilyInvite invite) async {
    await Clipboard.setData(ClipboardData(text: invite.url));
    customSnackBar(text: 'Invitation link copied.');
  }

  Future<void> setRole(FamilyPerson p, String role) => _run(
    () => _api.setRole(p.id, role),
    '${p.displayName} is now ${role == 'admin' ? 'an admin' : 'a member'}.',
  );

  Future<void> remove(FamilyPerson p) => _run(
    () => _api.remove(p.id),
    '${p.displayName} was removed from your family.',
  );

  Future<void> leave() =>
      _run(_api.leave, 'You left the family. Your own grocery list is back.');
}
