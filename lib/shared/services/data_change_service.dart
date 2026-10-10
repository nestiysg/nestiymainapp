import 'package:get/get.dart';

/// Service to notify listeners when data changes across the app
/// This allows components to sync data without tightly coupling controllers
class DataChangeService extends GetxService {
  final dataChanged = RxBool(false);

  /// Trigger a notification that data has changed
  /// This is called by controllers when items are added, updated, or deleted
  void notifyDataChanged() {
    dataChanged.toggle();
  }
}
