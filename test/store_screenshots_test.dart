// App Store screenshots of the real screens, with sample data from a fake
// nestiy.com.
//
//   flutter test test/store_screenshots_test.dart --update-goldens \
//     --dart-define=STORE_SHOTS=../store/raw
//
// Writes store/raw/{iphone,iphone-large,ipad}/NN-name.png (skipped without
// STORE_SHOTS). store/frame.py then adds the captions.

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
import 'package:nestiy_mobile_app/modules/category_low_stock/widgets/find_in_stores_sheet.dart';
import 'package:nestiy_mobile_app/modules/home/controllers/nav_controller.dart';
import 'package:nestiy_mobile_app/modules/pro/services/pro_service.dart';
import 'package:nestiy_mobile_app/routes/app_pages.dart';
import 'package:nestiy_mobile_app/routes/app_routes.dart';
import 'package:nestiy_mobile_app/shared/services/data_change_service.dart';
import 'package:nestiy_mobile_app/shared/services/family_service.dart';
import 'package:nestiy_mobile_app/shared/services/storage_service.dart';
import 'package:nestiy_mobile_app/shared/services/theme_service.dart';
import 'package:nestiy_mobile_app/shared/services/tips_service.dart';
import 'package:nestiy_mobile_app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _out = String.fromEnvironment('STORE_SHOTS');

/// The devices App Store Connect asks for: (folder, logical size, pixel ratio, safe area).
const _devices = [
  ('iphone', Size(402, 874), 3.0, EdgeInsets.only(top: 62, bottom: 34)), // 6.3" → 1206 × 2622
  ('iphone-large', Size(440, 956), 3.0, EdgeInsets.only(top: 62, bottom: 34)), // 6.9" → 1320 × 2868
  ('ipad', Size(1032, 1376), 2.0, EdgeInsets.only(top: 24, bottom: 20)), // 13" → 2064 × 2752
];

/* ---------------- a fake nestiy.com with sample data ---------------- */

final _now = DateTime.now().millisecondsSinceEpoch;

const _groupNames = {
  'fridge': 'Fridge & Dairy',
  'pantry': 'Pantry',
  'fruit': 'Fruit & Veg',
  'bathroom': 'Bathroom',
  'cleaning': 'Cleaning',
};

// (group, name, unit, stock, low-stock limit)
const _sample = [
  ('fridge', 'Fresh Milk 2L', 'bottle', 0, 2),
  ('fridge', 'Free-range Eggs', 'dozen', 1, 2),
  ('fridge', 'Greek Yoghurt', 'cup', 4, 3),
  ('fridge', 'Cheddar Cheese', 'pack', 2, 1),
  ('fridge', 'Butter', 'pack', 1, 1),
  ('pantry', 'Jasmine Rice 5kg', 'pack', 1, 1),
  ('pantry', 'Olive Oil', 'bottle', 0, 1),
  ('pantry', 'Spaghetti', 'pack', 3, 2),
  ('pantry', 'Rolled Oats', 'box', 2, 1),
  ('pantry', 'Coffee Beans', 'pack', 1, 2),
  ('fruit', 'Bananas', 'pcs', 2, 6),
  ('fruit', 'Apples', 'pcs', 8, 4),
  ('fruit', 'Tomatoes', 'pcs', 5, 4),
  ('fruit', 'Baby Spinach', 'pack', 1, 1),
  ('bathroom', 'Toilet Paper', 'pack', 1, 2),
  ('bathroom', 'Toothpaste', 'pcs', 2, 1),
  ('bathroom', 'Shampoo', 'bottle', 1, 1),
  ('cleaning', 'Dish Soap', 'bottle', 1, 1),
  ('cleaning', 'Laundry Liquid', 'bottle', 2, 1),
];

Map<String, dynamic> _item(int i) {
  final (g, name, unit, stock, limit) = _sample[i];
  return {
    'id': 'it$i',
    'itemCode': 'ITEM-${1000 + i}',
    'qrCode': 'ITEM-${1000 + i}',
    'name': name,
    'groupId': g,
    'groupCode': 'NST-$g',
    'groupName': _groupNames[g],
    'category': _groupNames[g],
    'unit': unit,
    'currentStock': stock,
    'lowStockLimit': limit,
    'isLowStock': stock < limit,
    'imageUrl': null,
    'thumbUrl': null,
    'largeUrl': null,
    'photoId': null,
    'createdAt': _now - i * 3600000,
    'updatedAt': _now,
  };
}

final _items = [for (var i = 0; i < _sample.length; i++) _item(i)];

List<Map<String, dynamic>> get _groups => [
  for (final (i, e) in _groupNames.entries.indexed)
    {
      'id': e.key,
      'groupCode': 'NST-${e.key}',
      'name': e.value,
      'totalItems': _items.where((x) => x['groupId'] == e.key).length,
      'lowStockCount': _items.where((x) => x['groupId'] == e.key && x['isLowStock'] == true).length,
      'createdAt': _now - (10 - i) * 86400000,
      'updatedAt': _now,
    },
];

const _free = {'groceryFamily': 1, 'groceryGroups': 2, 'groceryItemsPerGroup': 10, 'grocerySearchesPerMonth': 10};
const _unlimited = {'groceryFamily': null, 'groceryGroups': null, 'groceryItemsPerGroup': null, 'grocerySearchesPerMonth': null};

final _family = {
  'ok': true,
  'role': 'owner',
  'owner': {'id': 1, 'name': 'Ann Lee', 'email': 'ann@example.com'},
  'members': [
    {'id': 2, 'name': 'Ben Lee', 'email': 'ben@example.com', 'role': 'admin', 'joinedAt': _now - 9 * 86400000},
    {'id': 3, 'name': 'Mia Lee', 'email': 'mia@example.com', 'role': 'member', 'joinedAt': _now - 3 * 86400000},
  ],
  'maxMembers': 10,
};

Future<http.Response> _server(http.Request req) async {
  final q = req.url.queryParameters;
  final endpoint = req.url.pathSegments.last.replaceAll('.php', '');
  final action = q['action'];
  Map<String, dynamic> body = {'ok': true};
  if (endpoint == 'auth') {
    body = {'ok': true, 'user': _user};
  } else if (endpoint == 'family' && action == 'status') {
    body = _family;
  } else if (action == 'groups') {
    body = {'ok': true, 'groups': _groups};
  } else if (action == 'items') {
    var list = _items.where((i) => q['groupId'] == null || i['groupId'] == q['groupId']);
    if (q['lowStock'] == '1') list = list.where((i) => i['isLowStock'] == true);
    final sorted = list.toList()..sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
    body = {'ok': true, 'items': sorted};
  } else if (action == 'summary') {
    final low = _items.where((i) => i['isLowStock'] == true).toList();
    body = {
      'ok': true,
      'totalGroups': _groupNames.length,
      'totalItems': _items.length,
      'lowStockCount': low.length,
      'lowStock': low.take(4).toList(),
    };
  } else if (action == 'find_in_stores') {
    Map<String, dynamic> l(String shop, String product, double price, String url) => {
      'retailer': shop,
      'product': product,
      'price': price.toStringAsFixed(2),
      'priceValue': price,
      'currency': 'SGD',
      'sourceUrl': url,
    };
    body = {
      'ok': true,
      'items': [
        l('FairPrice', 'Meiji Fresh Milk 2L', 5.95, 'https://www.fairprice.com.sg/'),
        l('Sheng Siong', 'Farmhouse Fresh Milk 2L', 6.20, 'https://shengsiong.com.sg/'),
        l('Cold Storage', 'Meiji Fresh Milk 2L', 6.45, 'https://coldstorage.com.sg/'),
        l('RedMart', 'Greenfields Fresh Milk 2L', 6.60, 'https://redmart.lazada.sg/'),
        l('Giant', 'Marigold HL Milk 2L', 6.85, 'https://giant.sg/'),
      ],
      'sources': [],
      'searchedAt': _now,
      'cached': false,
    };
  } else if (action == 'plan') {
    body = {
      'ok': true,
      'familyRole': 'owner',
      'plan': {
        'id': 'free',
        'name': 'Free',
        'paid': false,
        'unlimited': false,
        'limits': _free,
        'usage': {
          'grocery': {'familyMembers': 1, 'groups': 2, 'mostItemsInGroup': 8, 'searchesThisMonth': 4},
        },
      },
      'ownPlan': {'id': 'free', 'name': 'Free', 'paid': false, 'unlimited': false},
    };
  } else if (action == 'plans') {
    body = {
      'ok': true,
      'free': _free,
      'plans': [
        {'id': 'pro-monthly', ..._unlimited, 'active': true},
        {'id': 'pro-yearly', ..._unlimited, 'active': true},
      ],
    };
  }
  return http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json'});
}

/// The App Store's subscriptions, as a person in Singapore sees them.
class _SampleStore implements ProStore {
  @override
  Future<List<StoreProduct>> products(Set<String> ids) async => const [
    StoreProduct('com.nestiy.app.pro.monthly', 'Nestiy Pro Monthly', r'S$9.98'),
    StoreProduct('com.nestiy.app.pro.yearly', 'Nestiy Pro Yearly', r'S$99.98'),
  ];
  @override
  Stream<List<StorePurchase>> get purchases => const Stream.empty();
  @override
  Future<bool> buy(String productId, {required String accountToken}) async => false;
  @override
  Future<void> restore() async {}
  @override
  Future<void> finish(StorePurchase p) async {}
}

final _user = {'id': 1, 'email': 'ann@example.com', 'name': 'Ann Lee', 'role': 'user', 'country': 'SG'};

/* ---------------- capture ---------------- */

Future<void> _loadFonts() async {
  final manrope = FontLoader('Manrope');
  for (final w in ['ExtraLight', 'Light', 'Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    manrope.addFont(Future.value(ByteData.sublistView(File('assets/fonts/Manrope-$w.ttf').readAsBytesSync())));
  }
  await manrope.load();
  final root = Platform.environment['FLUTTER_ROOT'] ?? File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
  }
}

void main() {
  setUpAll(_loadFonts);

  for (final (folder, size, dpr, safe) in _devices) {
    group(folder, skip: _out.isEmpty, () {
      Future<void> start(WidgetTester tester, {bool dark = false}) async {
        Get.reset();
        SharedPreferences.setMockInitialValues({
          'theme_mode': dark ? 'dark' : 'light',
          'nestiy_tour_seen': true,
          'nestiy_tips_dismissed': ['finance_moved', 'grocery_groups', 'group_items', 'add_item', 'family_intro'],
        });
        tester.view.physicalSize = size * dpr;
        tester.view.devicePixelRatio = dpr;
        tester.view.padding = FakeViewPadding(top: safe.top * dpr, bottom: safe.bottom * dpr);
        tester.view.viewPadding = FakeViewPadding(top: safe.top * dpr, bottom: safe.bottom * dpr);
        addTearDown(tester.view.reset);

        await Get.putAsync(() => StorageService().init(), permanent: true);
        Get.put(ThemeService().init(), permanent: true);
        Get.put(TipsService().init(), permanent: true);
        final api = Get.put(ApiClient(httpClient: MockClient(_server)), permanent: true)..token = 't';
        final auth = Get.put(AuthService(api), permanent: true);
        auth.user.value = AppUser.fromJson(_user);
        debugInAppPurchaseAvailable = true;
        Get.put(ProService(store: _SampleStore()).init(), permanent: true);
        Get.put(DataChangeService(), permanent: true);
        // No app links in a test: the family status is set straight away.
        Get.put(FamilyService(), permanent: true).setStatus(FamilyStatus.fromJson(_family));

        await tester.pumpWidget(
          GetMaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            getPages: AppPages.routes,
            initialRoute: Routes.HOME,
            // Nothing transparent in the capture.
            builder: (context, child) => ColoredBox(color: AppTheme.backgroundColor, child: child),
          ),
        );
        await settle(tester);
      }

      Future<void> shot(WidgetTester tester, String name) async {
        await tester.runAsync(() async {
          for (final e in tester.allElements.where((e) => e.widget is Image).toList()) {
            await precacheImage((e.widget as Image).image, e);
          }
          await Future<void>.delayed(const Duration(milliseconds: 200));
        });
        await settle(tester);
        await expectLater(find.byType(GetMaterialApp), matchesGoldenFile('$_out/$folder/$name.png'));
      }

      testWidgets('01 dashboard', (tester) async {
        await start(tester);
        await shot(tester, '01-dashboard');
      });

      testWidgets('02 groups', (tester) async {
        await start(tester);
        Get.find<NavController>().changePage(1);
        await settle(tester);
        await shot(tester, '02-groups');
      });

      testWidgets('03 group', (tester) async {
        await start(tester);
        Get.toNamed(Routes.groupItems('fridge', 'Fridge & Dairy'));
        await settle(tester);
        await shot(tester, '03-group');
      });

      testWidgets('04 shopping list', (tester) async {
        await start(tester);
        Get.toNamed(Routes.CATEGORY_LOW_STOCK);
        await settle(tester);
        await shot(tester, '04-shopping-list');
      });

      testWidgets('05 ask nestiy', (tester) async {
        await start(tester);
        Get.toNamed(Routes.CATEGORY_LOW_STOCK);
        await settle(tester);
        FindInStoresSheet.show(Get.context!, 'Fresh Milk 2L');
        await settle(tester);
        await shot(tester, '05-ask-nestiy');
      });

      testWidgets('06 family', (tester) async {
        await start(tester);
        Get.toNamed(Routes.FAMILY);
        await settle(tester);
        await shot(tester, '06-family');
      });

      testWidgets('07 add item', (tester) async {
        await start(tester);
        Get.toNamed(Routes.ADD_ITEM);
        await settle(tester);
        await shot(tester, '07-add-item');
      });

      testWidgets('08 dark', (tester) async {
        await start(tester, dark: true);
        await shot(tester, '08-dark');
      });

      testWidgets('09 nestiy pro', (tester) async {
        await start(tester);
        Get.toNamed(Routes.PRO);
        await settle(tester);
        await shot(tester, '09-pro');
        // For App Review (each subscription needs a screenshot of where it's sold): scrolled
        // to the Subscribe button and the renewal terms; not framed (store/review/).
        final list = tester.state<ScrollableState>(find.byType(Scrollable).last);
        list.position.jumpTo(list.position.maxScrollExtent);
        await settle(tester);
        await shot(tester, 'review-pro');
      });
    });
  }
}

/// Lets requests answer and screens draw. Not pumpAndSettle: Nestiy
/// floats forever.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
