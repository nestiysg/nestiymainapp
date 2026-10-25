// Path segments — used internally in AppPages children
// ignore_for_file: constant_identifier_names

abstract class Paths {
  static const String SPLASH = '/splash';
  static const String LOGIN = '/login';
  static const String MOVE_ACCOUNT = '/move-account';
  static const String ONBOARDING = '/onboarding';
  static const String FAMILY = '/family';
  static const String FAMILY_JOIN = '/family-join';
  static const String REGISTER = '/register';
  static const String FORGOT_PASSWORD = '/forgot-password';
  static const String HOME = '/home';
  static const String DASHBOARD = '/dashboard';
  static const String GROUPS = '/groups';
  static const String CREATE_GROUP = '/create-group';
  static const String CREATE_FINANCE_GROUP = '/create-finance-group';
  static const String ADD_ITEM = '/add-item';
  static const String ADD_FINANCE_ITEM = '/add-finance-item';
  static const String ALL_ALERTS = '/all-alerts';
  static const String GROUP_ITEMS = '/group-items/:groupId/:groupName';
  static const String GROUP_LOW_STOCK =
      '/group-items/:groupId/:groupName/low-stock';
  static const String SCAN = '/scan';
  static const String SCAN_RESULT = '/scan-result';
  static const String WEB_PAGE = '/web-page';
  static const String DELETE_ACCOUNT = '/delete-account';
  static const String SETTINGS = '/settings';
  static const String PROFILE = '/profile';
  static const String NOT_FOUND = '/notfound';
  static const String CATEGORY_LOW_STOCK = '/category-low-stock';
  static const String RECURRING_RULES = '/recurring-rules';
}

// Full navigable routes — use these everywhere with Get.toNamed()
abstract class Routes {
  static const String SPLASH = Paths.SPLASH;
  static const String LOGIN = Paths.LOGIN;
  static const String MOVE_ACCOUNT = Paths.MOVE_ACCOUNT;
  static const String ONBOARDING = Paths.ONBOARDING;
  static const String FAMILY = Paths.FAMILY;
  static const String FAMILY_JOIN = Paths.FAMILY_JOIN;
  static const String REGISTER = Paths.REGISTER;
  static const String FORGOT_PASSWORD = Paths.FORGOT_PASSWORD;
  static const String HOME = Paths.HOME;
  static const String DASHBOARD = Paths.HOME + Paths.DASHBOARD;
  static const String GROUPS = Paths.HOME + Paths.GROUPS;
  static const String CREATE_GROUP = Paths.HOME + Paths.CREATE_GROUP;
  static const String CREATE_FINANCE_GROUP =
      Paths.HOME + Paths.CREATE_FINANCE_GROUP;
  static const String ADD_ITEM = Paths.HOME + Paths.ADD_ITEM;
  static const String ADD_FINANCE_ITEM = Paths.HOME + Paths.ADD_FINANCE_ITEM;
  static const String ALL_ALERTS = Paths.HOME + Paths.ALL_ALERTS;
  static const String CATEGORY_LOW_STOCK =
      Paths.HOME + Paths.CATEGORY_LOW_STOCK;
  static const String RECURRING_RULES = Paths.HOME + Paths.RECURRING_RULES;
  static String groupItems(String groupId, String groupName) {
    final encodedName = Uri.encodeComponent(groupName);
    return '${Paths.HOME}/group-items/$groupId/$encodedName';
  }

  static String groupLowStock(String groupId, String groupName) {
    final encodedName = Uri.encodeComponent(groupName);
    return '${Paths.HOME}/group-items/$groupId/$encodedName/low-stock';
  }

  static String financeItems(String groupId, String groupName) {
    final encodedName = Uri.encodeComponent(groupName);
    return '${Paths.HOME}/finance-items/$groupId/$encodedName';
  }

  static const String SCAN = Paths.HOME + Paths.SCAN;
  static const String SCAN_RESULT = Paths.HOME + Paths.SCAN_RESULT;
  static const String WEB_PAGE = Paths.WEB_PAGE;
  static const String DELETE_ACCOUNT = Paths.HOME + Paths.DELETE_ACCOUNT;
  static const String SETTINGS = Paths.HOME + Paths.SETTINGS;
  static const String PROFILE = Paths.HOME + Paths.PROFILE;
  static const String NOT_FOUND = Paths.NOT_FOUND;
}

// Backwards-compatible alias
typedef AppRoutes = Routes;
