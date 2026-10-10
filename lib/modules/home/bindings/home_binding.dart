import 'package:get/get.dart';
import 'package:nestiy_mobile_app/modules/dashboard/bindings/dashboard_binding.dart';
import 'package:nestiy_mobile_app/modules/finance/bindings/finance_binding.dart';
import 'package:nestiy_mobile_app/modules/groups/bindings/groups_binding.dart';
import 'package:nestiy_mobile_app/modules/home/controllers/nav_controller.dart';
import 'package:nestiy_mobile_app/modules/scan/bindings/scan_binding.dart';
import 'package:nestiy_mobile_app/modules/settings/bindings/settings_binding.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => NavController());
    DashboardBinding().dependencies();
    GroupsBinding().dependencies();
    FinanceBinding().dependencies();
    ScanBinding().dependencies();
    SettingsBinding().dependencies();
  }
}
