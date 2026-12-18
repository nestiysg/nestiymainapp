// When the account reaches a limit, nestiy.com refuses the change and the app
// shows a notice saying which limit was reached and the plain-text line
// "Manage your account at nestiy.com" (not a link). It never sells anything,
// names plans or prices, or says where to buy; nor does Settings.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nestiy_mobile_app/api/api_client.dart';
import 'package:nestiy_mobile_app/api/family_api.dart';
import 'package:nestiy_mobile_app/models/app_user.dart';
import 'package:nestiy_mobile_app/modules/auth/services/auth_service.dart';
import 'package:nestiy_mobile_app/modules/home/controllers/nav_controller.dart';
import 'package:nestiy_mobile_app/modules/membership/membership_notice.dart';
import 'package:nestiy_mobile_app/routes/app_pages.dart';
import 'package:nestiy_mobile_app/routes/app_routes.dart';
import 'package:nestiy_mobile_app/shared/services/data_change_service.dart';
import 'package:nestiy_mobile_app/shared/services/family_service.dart';
import 'package:nestiy_mobile_app/shared/services/storage_service.dart';
import 'package:nestiy_mobile_app/shared/services/theme_service.dart';
import 'package:nestiy_mobile_app/shared/services/tips_service.dart';
import 'package:nestiy_mobile_app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

String? _limit;

Future<http.Response> _server(http.Request req) async {
  final q = req.url.queryParameters;
  http.Response json(Map<String, dynamic> b, [int status = 200]) =>
      http.Response(jsonEncode(b), status, headers: {'content-type': 'application/json'});
  if (req.url.path.endsWith('auth.php')) return json({'ok': true, 'user': _user});
  if (q['action'] == 'group_save' && _limit != null) {
    return json({
      'ok': false,
      'code': 'plan_limit',
      'limit': _limit,
      'max': 2,
      'error': 'Your Free plan includes 2 grocery groups. Go Nestiy Pro for unlimited groups.',
    }, 402);
  }
  return json({'ok': true, 'groups': [], 'items': [], 'totalGroups': 0, 'totalItems': 0, 'lowStockCount': 0, 'lowStock': []});
}

final _user = {'id': 1, 'email': 'ann@example.com', 'name': 'Ann', 'role': 'user', 'country': 'SG'};

const _unwanted = ['pro', 'free', 'plan', 'buy', 'purchase', 'price', 'subscri', 'upgrade', 'premium', 'unlimited', 'membership', 'trial'];
// ("member" alone is a family role here, so only "membership" is checked.)

Future<void> _fonts() async {
  final manrope = FontLoader('Manrope');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    manrope.addFont(Future.value(ByteData.sublistView(File('assets/fonts/Manrope-$w.ttf').readAsBytesSync())));
  }
  await manrope.load();
}

Future<void> _start(WidgetTester tester) async {
  Get.reset();
  SharedPreferences.setMockInitialValues({'nestiy_tour_seen': true});
  tester.view.physicalSize = const Size(1206, 4000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await Get.putAsync(() => StorageService().init(), permanent: true);
  Get.put(ThemeService().init(), permanent: true);
  Get.put(TipsService().init(), permanent: true);
  final api = Get.put(ApiClient(httpClient: MockClient(_server)), permanent: true)..token = 't';
  Get.put(AuthService(api), permanent: true).user.value = AppUser.fromJson(_user);
  Get.put(DataChangeService(), permanent: true);
  Get.put(FamilyService(), permanent: true).setStatus(FamilyStatus.fromJson({'role': 'none', 'members': []}));
  await tester.pumpWidget(GetMaterialApp(theme: AppTheme.lightTheme, getPages: AppPages.routes, initialRoute: Routes.HOME));
  await settle(tester);
}

/// Every word on screen, lower case.
String _words(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(find.byType(Text))) t.data ?? t.textSpan?.toPlainText() ?? '',
  for (final t in tester.widgetList<RichText>(find.byType(RichText))) t.text.toPlainText(),
].join(' ').toLowerCase();

void _noSalesWords(WidgetTester tester) {
  final words = _words(tester);
  for (final w in _unwanted) {
    expect(RegExp('\\b$w').hasMatch(words), isFalse, reason: '"$w" on screen: $words');
  }
}

void main() {
  setUpAll(_fonts);

  for (final (limit, title) in [
    ('grocery_groups', 'Grocery groups are full'),
    ('grocery_items', 'This group is full'),
    ('grocery_family', 'The family is full'),
    ('grocery_searches', 'That’s all the searches for this month'),
  ]) {
    testWidgets('$limit: the notice says which limit, with no talk of plans or buying', (tester) async {
      _limit = limit;
      await _start(tester);
      Object? error;
      await tester.runAsync(() async {
        try {
          await Get.find<ApiClient>().post('grocery', 'group_save', {'name': 'Bathroom'});
        } catch (e) {
          error = e;
        }
      });
      expect(showIfLimitReached(error!), isTrue);
      await settle(tester);
      expect(find.text(title), findsOneWidget);
      final (t, m) = membershipNoticeText(limit);
      expect('$t $m', isNot(contains('nestiy.com'))); // the title and message stay neutral
      // the one account line, as plain text: not a link, nothing to tap
      final line = find.text(membershipNoticeAccountLine);
      expect(line, findsOneWidget);
      expect(membershipNoticeAccountLine, 'Manage your account at nestiy.com');
      expect(find.ancestor(of: line, matching: find.byType(GestureDetector)), findsNothing);
      expect(find.ancestor(of: line, matching: find.byType(InkWell)), findsNothing);
      expect(find.textContaining('Free plan'), findsNothing); // the server's own wording is not shown
      _noSalesWords(tester);
      await tester.tap(find.text('OK'));
      await settle(tester);
      expect(find.text(title), findsNothing);
      _limit = null;
      await done(tester);
    });
  }

  test('other errors are left to the screen', () {
    expect(showIfLimitReached(ApiException('Server error.', status: 500)), isFalse);
    expect(showIfLimitReached(Exception('x')), isFalse);
  });

  testWidgets('Settings sells nothing', (tester) async {
    await _start(tester);
    Get.find<NavController>().changePage(3);
    await settle(tester);
    expect(find.text('FAMILY'), findsOneWidget); // it is the Settings screen
    _noSalesWords(tester);
    await done(tester);
  });
}

Future<void> done(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
