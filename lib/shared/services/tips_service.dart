import 'package:get/get.dart';

import 'storage_service.dart';

/// Remembers which Nestiy tips were closed and whether the app tour was seen.
class TipsService extends GetxService {
  static const _dismissedKey = 'nestiy_tips_dismissed';
  static const _tourKey = 'nestiy_tour_seen';

  final dismissed = <String>{}.obs;

  StorageService get _storage => Get.find<StorageService>();

  TipsService init() {
    dismissed.addAll(_storage.getStringList(_dismissedKey) ?? const []);
    return this;
  }

  bool isVisible(String id) => !dismissed.contains(id);

  Future<void> dismiss(String id) async {
    dismissed.add(id);
    await _storage.setStringList(_dismissedKey, dismissed.toList());
  }

  /// Shows every tip again (Settings).
  Future<void> showAllAgain() async {
    dismissed.clear();
    await _storage.remove(_dismissedKey);
  }

  bool get tourSeen => _storage.getBool(_tourKey) ?? false;
  Future<void> markTourSeen() => _storage.setBool(_tourKey, true);
}
