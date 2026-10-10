import 'package:get/get.dart';
import 'shared/services/push_notification_service.dart';
import 'shared/services/storage_service.dart';
import 'shared/services/data_change_service.dart';

Future<void> initDependencies() async {
  // Initialize Storage Service
  await Get.putAsync<StorageService>(
    () => StorageService().init(),
    permanent: true,
  );

  // Initialize Push Notifications
  await Get.putAsync<PushNotificationService>(
    () => PushNotificationService().init(),
    permanent: true,
  );

  // Initialize Data Change Service
  Get.put<DataChangeService>(DataChangeService(), permanent: true);
}
