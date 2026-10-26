import 'package:get/get.dart';
import 'api/api_client.dart';
import 'modules/auth/services/auth_service.dart';
import 'shared/services/push_notification_service.dart';
import 'shared/services/storage_service.dart';
import 'shared/services/theme_service.dart';
import 'shared/services/tips_service.dart';
import 'shared/services/data_change_service.dart';
import 'shared/services/family_service.dart';
import 'modules/pro/services/pro_service.dart';

Future<void> initDependencies() async {
  // Initialize Storage Service
  await Get.putAsync<StorageService>(
    () => StorageService().init(),
    permanent: true,
  );

  // Light / dark theme (needs StorageService)
  Get.put<ThemeService>(ThemeService().init(), permanent: true);
  Get.put<TipsService>(TipsService().init(), permanent: true);

  // nestiy.com API and the signed-in account (restored from the phone's keychain)
  final api = Get.put<ApiClient>(ApiClient(), permanent: true);
  final auth = Get.put<AuthService>(AuthService(api), permanent: true);
  await auth.restore();

  // Free or Nestiy Pro (the same plan in every Nestiy product), and App Store subscriptions
  Get.put<ProService>(ProService().init(), permanent: true);

  // Initialize Push Notifications
  await Get.putAsync<PushNotificationService>(
    () => PushNotificationService().init(),
    permanent: true,
  );

  // Initialize Data Change Service
  Get.put<DataChangeService>(DataChangeService(), permanent: true);

  // My Grocery family (role, invitation links)
  Get.put<FamilyService>(FamilyService().init(), permanent: true);
}
