// Nestiy Pro in My Grocery: the App Store subscription goes to nestiy.com and
// turns the account Pro; the free plan's limits (refused by nestiy.com) bring
// up Nestiy with the way to Pro; a family works under its owner's plan.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nestiy_mobile_app/api/api_client.dart';
import 'package:nestiy_mobile_app/models/app_user.dart';
import 'package:nestiy_mobile_app/modules/auth/services/auth_service.dart';
import 'package:nestiy_mobile_app/modules/pro/models/grocery_plan.dart';
import 'package:nestiy_mobile_app/modules/pro/pages/pro_page.dart';
import 'package:nestiy_mobile_app/modules/pro/services/pro_service.dart';
import 'package:nestiy_mobile_app/modules/pro/widgets/plan_limit_sheet.dart';
import 'package:nestiy_mobile_app/routes/app_routes.dart';
import 'package:nestiy_mobile_app/shared/services/storage_service.dart';
import 'package:nestiy_mobile_app/shared/services/theme_service.dart';
import 'package:nestiy_mobile_app/shared/services/tips_service.dart';
import 'package:nestiy_mobile_app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeStore implements ProStore {
  final _purchases = StreamController<List<StorePurchase>>.broadcast();
  final bought = <(String, String)>[];
  final finished = <String>[];

  @override
  Future<List<StoreProduct>> products(Set<String> ids) async => [
    const StoreProduct('com.nestiy.app.pro.monthly', 'Nestiy Pro Monthly', r'S$9.98'),
    const StoreProduct('com.nestiy.app.pro.yearly', 'Nestiy Pro Yearly', r'S$99.98'),
  ];

  @override
  Stream<List<StorePurchase>> get purchases => _purchases.stream;

  @override
  Future<bool> buy(String productId, {required String accountToken}) async {
    bought.add((productId, accountToken));
    scheduleMicrotask(() => send(productId, 'tx${bought.length}'));
    return true;
  }

  void send(String productId, String tx) => _purchases.add([
    StorePurchase(productId: productId, status: StorePurchaseStatus.purchased, transactionId: tx, signedTransaction: 'jws-$tx'),
  ]);

  @override
  Future<void> restore() async {}

  @override
  Future<void> finish(StorePurchase p) async => finished.add(p.transactionId!);
}

const _free = {'groceryFamily': 1, 'groceryGroups': 2, 'groceryItemsPerGroup': 10, 'grocerySearchesPerMonth': 10};
const _none = {'groceryFamily': null, 'groceryGroups': null, 'groceryItemsPerGroup': null, 'grocerySearchesPerMonth': null};

Map<String, dynamic> _plan({required bool pro}) => {
  'id': pro ? 'pro-yearly' : 'free',
  'name': pro ? 'Pro — 12 months' : 'Free',
  'paid': pro,
  'unlimited': false,
  'expiresAt': pro ? DateTime(2027, 10, 26).millisecondsSinceEpoch : null,
  'limits': pro ? _none : _free,
  'usage': {
    'grocery': {'familyMembers': 1, 'groups': 2, 'mostItemsInGroup': 7, 'searchesThisMonth': 3},
  },
};

final _user = {'id': 7, 'email': 'ann@example.com', 'name': 'Ann', 'role': 'user', 'country': 'SG'};

void main() {
  late FakeStore store;
  late List<(String, Map<String, dynamic>)> posted;
  var isPro = false;
  var familyRole = 'owner';
  Map<String, dynamic>? verifyError; // answer apple_verify with this (status 409)

  Future<http.Response> server(http.Request req) async {
    final action = req.url.queryParameters['action'];
    final endpoint = req.url.pathSegments.last.replaceAll('.php', '');
    if (req.method == 'POST') posted.add((action!, (jsonDecode(req.body) as Map).cast<String, dynamic>()));
    http.Response json(Map<String, dynamic> b, [int status = 200]) =>
        http.Response(jsonEncode(b), status, headers: {'content-type': 'application/json'});
    if (endpoint == 'auth') return json({'ok': true, 'user': _user});
    switch (action) {
      case 'plan':
        return json({
          'ok': true,
          'plan': _plan(pro: isPro),
          'familyRole': familyRole,
          'ownPlan': {'id': 'free', 'name': 'Free', 'paid': false, 'unlimited': false},
        });
      case 'plans':
        return json({
          'ok': true,
          'free': _free,
          'plans': [
            {'id': 'pro-monthly', 'months': 1, ..._none, 'active': true},
            {'id': 'pro-yearly', 'months': 12, ..._none, 'active': true},
          ],
        });
      case 'apple_verify':
        if (verifyError != null) return json(verifyError!, 409);
        isPro = true;
        return json({'ok': true});
      case 'group_save':
        return json({
          'ok': false,
          'code': 'plan_limit',
          'limit': 'grocery_groups',
          'max': 2,
          'error': 'Your Free plan includes 2 grocery groups. Go Nestiy Pro for unlimited groups.',
        }, 402);
      default:
        return json({'ok': true});
    }
  }

  Future<void> start(WidgetTester tester, {String route = Routes.PRO}) async {
    Get.reset();
    store = FakeStore();
    posted = [];
    verifyError = null;
    debugInAppPurchaseAvailable = true;
    SharedPreferences.setMockInitialValues({'nestiy_tour_seen': true});
    tester.view.physicalSize = const Size(1206, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await Get.putAsync(() => StorageService().init(), permanent: true);
    Get.put(ThemeService().init(), permanent: true);
    Get.put(TipsService().init(), permanent: true);
    final api = Get.put(ApiClient(httpClient: MockClient(server)), permanent: true)..token = 't';
    final auth = Get.put(AuthService(api), permanent: true);
    auth.user.value = AppUser.fromJson(_user);
    Get.put(ProService(store: store).init(), permanent: true);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        getPages: [
          GetPage(
            name: '/',
            page: () => const Scaffold(body: SizedBox()),
          ),
          GetPage(name: Routes.PRO, page: () => const ProPage()),
        ],
      ),
    );
    await settle(tester);
    if (route != '/') {
      Get.toNamed(route);
      await settle(tester);
    }
  }

  testWidgets('the Pro page shows the limits set on nestiy.com and the App Store prices', (tester) async {
    isPro = false;
    familyRole = 'owner';
    await start(tester);
    expect(find.text('Grocery groups'), findsNWidgets(2)); // your use, and Free vs Pro
    expect(find.text('Ask Nestiy searches a month'), findsOneWidget);
    expect(find.text('Unlimited'), findsNWidgets(4));
    expect(find.text(r'S$99.98 / year'), findsOneWidget);
    expect(find.text(r'S$9.98 / month'), findsOneWidget);
    expect(find.text('2 of 2'), findsOneWidget); // groups used
    expect(find.text('3 of 10'), findsOneWidget); // searches this month
    expect(find.textContaining('renews automatically'), findsOneWidget);
    expect(find.text('Restore purchases'), findsOneWidget);
    await done(tester);
  });

  testWidgets('subscribing sends the App Store purchase to nestiy.com and the account turns Pro', (tester) async {
    isPro = false;
    familyRole = 'owner';
    await start(tester);
    await tester.tap(find.byKey(const ValueKey('option-com.nestiy.app.pro.monthly')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('subscribe')));
    await settle(tester);

    expect(store.bought, [('com.nestiy.app.pro.monthly', appAccountToken(7))]);
    final verify = posted.firstWhere((p) => p.$1 == 'apple_verify').$2;
    expect(verify['signedTransaction'], 'jws-tx1');
    expect(verify['productId'], 'com.nestiy.app.pro.monthly');
    expect(store.finished, ['tx1']);
    expect(Get.find<ProService>().isPro, isTrue);
    expect(find.text('You have Pro — 12 months'), findsOneWidget);
    await done(tester);
  });

  testWidgets('no connection keeps the purchase to send again', (tester) async {
    isPro = false;
    await start(tester);
    verifyError = {'ok': false, 'error': 'Server error. Please try again.'};
    store.send('com.nestiy.app.pro.yearly', 'tx5');
    await settle(tester);
    expect(store.finished, isEmpty);
    await done(tester);
  });

  testWidgets('a family member sees that the family uses the owner\'s plan', (tester) async {
    isPro = false;
    familyRole = 'member';
    await start(tester);
    expect(find.textContaining('uses the family owner’s Free plan'), findsOneWidget);
    expect(find.text('2 of 2'), findsNothing);
    await done(tester);
  });

  testWidgets('the free limit brings up Nestiy with the way to Pro', (tester) async {
    isPro = false;
    familyRole = 'owner';
    await start(tester, route: '/');
    Object? error;
    await tester.runAsync(() async {
      try {
        await Get.find<ApiClient>().post('grocery', 'group_save', {'name': 'Bathroom'});
      } catch (e) {
        error = e;
      }
    });
    expect(error, isA<ApiException>().having((e) => e.isPlanLimit, 'plan limit', true));
    expect(showIfPlanLimit(error!), isTrue);
    await settle(tester);
    expect(find.text('That’s all your grocery groups'), findsOneWidget);
    expect(find.textContaining('2 grocery groups'), findsOneWidget);
    await tester.tap(find.text('See Nestiy Pro'));
    await settle(tester);
    expect(Get.currentRoute, Routes.PRO);
    await done(tester);
  });

  test('other errors are left to the screen', () {
    expect(showIfPlanLimit(ApiException('Server error.', status: 500)), isFalse);
    expect(showIfPlanLimit(Exception('x')), isFalse);
  });

  test('the plan from nestiy.com', () {
    final p = GroceryPlan.fromJson(_plan(pro: false));
    expect(p.isPro, isFalse);
    expect((p.limits.family, p.limits.groups, p.limits.itemsPerGroup, p.limits.searchesPerMonth), (1, 2, 10, 10));
    expect((p.usage.groups, p.usage.mostItemsInGroup, p.usage.searchesThisMonth), (2, 7, 3));
    final pro = GroceryPlan.fromJson(_plan(pro: true));
    expect(pro.isPro, isTrue);
    expect(pro.limits.none, isTrue);
    expect(pro.expiresAt, DateTime(2027, 10, 26));
    final member = GroceryPlan.fromJson(_plan(pro: true), familyRole: 'member', own: {'paid': false});
    expect(member.isFamilyOwner, isFalse);
    expect(member.ownIsPro, isFalse);
  });
}

/// Lets snackbars run out and closes the app, so nothing is left running.
Future<void> done(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

/// Lets requests answer and screens draw. Not pumpAndSettle: Nestiy floats forever.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
