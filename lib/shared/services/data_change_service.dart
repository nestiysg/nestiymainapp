import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Tells the open pages that grocery data changed, so they reload by themselves: after the
/// person changes something (any page calls [notifyDataChanged]) and when the app comes back to
/// the front (a family member may have changed things on another phone).
class DataChangeService extends GetxService with WidgetsBindingObserver {
  final dataChanged = RxBool(false);

  void notifyDataChanged() => dataChanged.toggle();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) notifyDataChanged();
  }
}

/// For a page's controller: [reloadQuietly] runs (once, shortly after) whenever the data changes,
/// without a spinner, so the list just updates in place.
mixin LiveRefresh on GetxController {
  Worker? _changes;
  Timer? _soon;

  Future<void> reloadQuietly();

  void listenForChanges() {
    if (!Get.isRegistered<DataChangeService>()) return;
    _changes = ever(Get.find<DataChangeService>().dataChanged, (_) {
      _soon?.cancel();
      _soon = Timer(const Duration(milliseconds: 250), () {
        if (!isClosed) reloadQuietly();
      });
    });
  }

  @override
  void onClose() {
    _changes?.dispose();
    _soon?.cancel();
    super.onClose();
  }
}
