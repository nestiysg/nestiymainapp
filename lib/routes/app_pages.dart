import 'package:get/get.dart';

import '../modules/alerts/bindings/alerts_binding.dart';
import '../modules/alerts/pages/all_alert_items_page.dart';
import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/pages/forgot_password_page.dart';
import '../modules/auth/pages/login_page.dart';
import '../modules/auth/pages/move_account_page.dart';
import '../modules/auth/pages/register_page.dart';
import '../modules/dashboard/bindings/dashboard_binding.dart';
import '../modules/dashboard/pages/dashboard_page.dart';
import '../modules/finance/bindings/create_finance_group_binding.dart';
import '../modules/finance/pages/create_finance_group_page.dart';
import '../modules/finance/pages/recurring_rules_page.dart';
import '../modules/finance_items/bindings/add_finance_item_binding.dart';
import '../modules/finance_items/bindings/finance_items_binding.dart';
import '../modules/finance_items/pages/add_finance_item_page.dart';
import '../modules/finance_items/pages/finance_items_list_page.dart';
import '../modules/groups/bindings/create_group_binding.dart';
import '../modules/groups/bindings/groups_binding.dart';
import '../modules/groups/pages/create_group_page.dart';
import '../modules/groups/pages/groups_page.dart';
import '../modules/group_items/bindings/group_items_binding.dart';
import '../modules/group_items/pages/group_items_page.dart';
import '../modules/group_items/pages/low_stock_items_page.dart';
import '../modules/items/bindings/add_item_binding.dart';
import '../modules/items/pages/add_item_page.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/home_page.dart';
import '../modules/onboarding/onboarding_page.dart';
import '../modules/family/family_binding.dart';
import '../modules/family/family_join_page.dart';
import '../modules/family/family_page.dart';
import '../modules/profile_settings/bindings/profile_settings_binding.dart';
import '../modules/profile_settings/pages/profile_settings_page.dart';
import '../modules/delete_account/bindings/delete_account_binding.dart';
import '../modules/delete_account/pages/delete_account_page.dart';
import '../modules/settings/bindings/settings_binding.dart';
import '../modules/settings/pages/settings_page.dart';
import '../modules/scan/bindings/scan_binding.dart';
import '../modules/scan/pages/scan_page.dart';
import '../modules/scan_result/bindings/scan_result_binding.dart';
import '../modules/scan_result/pages/scan_result_page.dart';
import '../modules/web_page/bindings/web_page_binding.dart';
import '../modules/web_page/pages/web_page.dart';
import '../modules/category_low_stock/bindings/category_low_stock_binding.dart';
import '../modules/category_low_stock/pages/category_low_stock_page.dart';
import 'app_routes.dart';
import 'middleware/auth_middleware.dart';

abstract class AppPages {
  static const initial = Routes.HOME;

  static final routes = [
    // ── Public ────────────────────────────────────────────────
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.FAMILY,
      page: () => const FamilyPage(),
      binding: FamilyBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.FAMILY_JOIN,
      page: () => const FamilyJoinPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.ONBOARDING,
      page: () => const OnboardingPage(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.MOVE_ACCOUNT,
      page: () => const MoveAccountPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.REGISTER,
      page: () => const RegisterPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.FORGOT_PASSWORD,
      page: () => const ForgotPasswordPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.WEB_PAGE,
      page: () => const WebPage(),
      binding: WebPageBinding(),
    ),

    // ── Protected ─────────────────────────────────────────────
    GetPage(
      name: Routes.HOME,
      page: () => const HomePage(),
      binding: HomeBinding(),
      middlewares: [AuthMiddleware()],
      children: [
        GetPage(
          name: Paths.DASHBOARD,
          page: () => const DashboardPage(),
          binding: DashboardBinding(),
        ),
        GetPage(
          name: Paths.GROUPS,
          page: () => const GroupsPage(),
          binding: GroupsBinding(),
        ),
        GetPage(
          name: Paths.CREATE_GROUP,
          page: () => const CreateGroupPage(),
          binding: CreateGroupBinding(),
        ),
        GetPage(
          name: Paths.CREATE_FINANCE_GROUP,
          page: () => const CreateFinanceGroupPage(),
          binding: CreateFinanceGroupBinding(),
        ),
        GetPage(
          name: Paths.ADD_FINANCE_ITEM,
          page: () => const AddFinanceItemPage(),
          binding: AddFinanceItemBinding(),
        ),
        GetPage(
          name: Paths.ADD_ITEM,
          page: () => const AddItemPage(),
          binding: AddItemBinding(),
        ),
        GetPage(
          name: Paths.ALL_ALERTS,
          page: () => const AllAlertItemsPage(),
          binding: AlertsBinding(),
        ),
        GetPage(
          name: '/group-items/:groupId/:groupName',
          page: () => const GroupItemsPage(),
          binding: GroupItemsBinding(),
        ),
        GetPage(
          name: '/group-items/:groupId/:groupName/low-stock',
          page: () => const LowStockItemsPage(),
        ),
        GetPage(
          name: '/finance-items/:groupId/:groupName',
          page: () => const FinanceItemsListPage(),
          binding: FinanceItemsBinding(),
        ),
        GetPage(
          name: Paths.SCAN,
          page: () => const ScanPage(),
          binding: ScanBinding(),
        ),
        GetPage(
          name: Paths.SCAN_RESULT,
          page: () => const ScanResultPage(),
          binding: ScanResultBinding(),
        ),
        GetPage(
          name: Paths.SETTINGS,
          page: () => const SettingsPage(),
          binding: SettingsBinding(),
        ),
        GetPage(
          name: Paths.DELETE_ACCOUNT,
          page: () => const DeleteAccountPage(),
          binding: DeleteAccountBinding(),
        ),
        GetPage(
          name: Paths.PROFILE,
          page: () => const ProfileSettingsPage(),
          binding: ProfileSettingsBinding(),
        ),

        GetPage(
          name: Paths.CATEGORY_LOW_STOCK,
          page: () => const CategoryLowStockPage(),
          binding: CategoryLowStockBinding(),
        ),
        GetPage(
          name: Paths.RECURRING_RULES,
          page: () => const RecurringRulesPage(),
        ),
      ],
    ),
  ];
}
