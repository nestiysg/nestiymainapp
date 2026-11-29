// Receipt scan: nothing changes until the person confirms; only the ticked items are marked
// available, and lines not in the list are added only when ticked, to the group the person picks. How long items last: shown, and changed only by those who may.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nestiy_mobile_app/api/api_client.dart';
import 'package:nestiy_mobile_app/api/family_api.dart';
import 'package:nestiy_mobile_app/models/app_user.dart';
import 'package:nestiy_mobile_app/modules/auth/services/auth_service.dart';
import 'package:nestiy_mobile_app/modules/category_low_stock/controllers/category_low_stock_controller.dart';
import 'package:nestiy_mobile_app/modules/items/models/item_model.dart';
import 'package:nestiy_mobile_app/modules/items/widgets/usage_sheet.dart';
import 'package:nestiy_mobile_app/modules/receipt/receipt_scan_page.dart';
import 'package:nestiy_mobile_app/shared/services/data_change_service.dart';
import 'package:nestiy_mobile_app/shared/services/family_service.dart';
import 'package:nestiy_mobile_app/shared/services/storage_service.dart';
import 'package:nestiy_mobile_app/shared/services/theme_service.dart';
import 'package:nestiy_mobile_app/shared/services/tips_service.dart';
import 'package:nestiy_mobile_app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 11, 23, 10);
Map<String, dynamic> _itemJson({int? usage, int? manual, bool runningOut = false, int stock = 4, int limit = 2}) => {
  'id': 'milk',
  'itemCode': 'ITEM-1',
  'qrCode': 'ITEM-1',
  'name': 'Fresh Milk 2L',
  'groupId': 'g1',
  'groupName': 'Fridge',
  'unit': 'bottle',
  'currentStock': stock,
  'lowStockLimit': limit,
  'isLowStock': stock < limit,
  'lastFilledAt': _now.subtract(const Duration(days: 3)).millisecondsSinceEpoch,
  'usageDays': manual ?? usage,
  'usageDaysEstimated': usage,
  'usageDaysManual': manual,
  'runOutAt': usage == null ? null : _now.add(Duration(days: (manual ?? usage) - 3)).millisecondsSinceEpoch,
  'isRunningOut': runningOut,
  'createdAt': 0,
  'updatedAt': 0,
};

late List<(String, Object?)> _posted;
var _scanned = 0;
var _noGroups = false;

Future<http.Response> _server(http.Request req) async {
  final action = req.url.queryParameters['action'];
  http.Response json(Map<String, dynamic> b) => http.Response(jsonEncode(b), 200, headers: {'content-type': 'application/json'});
  if (req.url.path.endsWith('auth.php')) return json({'ok': true, 'user': _user});
  switch (action) {
    case 'receipt_scan':
      _scanned++;
      return json({
        'ok': true,
        'store': 'FairPrice',
        'matches': [
          {
            'itemId': 'milk',
            'name': 'Fresh Milk 2L',
            'unit': 'bottle',
            'groupName': 'Fridge',
            'currentStock': 1,
            'lowStockLimit': 2,
            'quantity': 3,
            'lines': ['MEIJI FRSH MLK 2L'],
          },
          {
            'itemId': 'eggs',
            'name': 'Eggs',
            'unit': 'dozen',
            'groupName': 'Fridge',
            'currentStock': 0,
            'lowStockLimit': 1,
            'quantity': 2,
            'lines': ['EGGS 10S'],
          },
        ],
        'unmatched': ['BANANAS 1.20', '2 APPLE 1.00'],
      });
    case 'groups':
      return json({
        'ok': true,
        'groups': _noGroups
            ? []
            : [
                {'id': 'g1', 'name': 'Fridge'},
                {'id': 'g2', 'name': 'Pantry'},
              ],
      });
    case 'group_save':
      final b = jsonDecode(req.body) as Map;
      _posted.add((action!, b));
      return json({
        'ok': true,
        'group': {'id': 'gNew', 'name': b['name']},
      });
    case 'item_save':
      final b = jsonDecode(req.body) as Map;
      _posted.add((action!, b));
      return json({
        'ok': true,
        'item': {..._itemJson(), 'id': 'new', 'name': b['name'], 'groupId': b['groupId']},
      });
    case 'receipt_apply':
      _posted.add((action!, jsonDecode(req.body)));
      return json({'ok': true, 'items': []});
    case 'item_usage':
      final b = jsonDecode(req.body) as Map;
      _posted.add((action!, b));
      return json({'ok': true, 'item': _itemJson(usage: 7, manual: b['usageDays'] as int?)});
  }
  return json({'ok': true});
}

final _user = {'id': 1, 'email': 'ann@example.com', 'name': 'Ann', 'role': 'user', 'country': 'SG'};

Future<void> _fonts() async {
  final manrope = FontLoader('Manrope');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    manrope.addFont(Future.value(ByteData.sublistView(File('assets/fonts/Manrope-$w.ttf').readAsBytesSync())));
  }
  await manrope.load();
}

Future<void> _start(WidgetTester tester, Widget home, {String role = 'owner'}) async {
  Get.reset();
  _posted = [];
  _scanned = 0;
  _noGroups = false;
  SharedPreferences.setMockInitialValues({'nestiy_tour_seen': true});
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await Get.putAsync(() => StorageService().init(), permanent: true);
  Get.put(ThemeService().init(), permanent: true);
  Get.put(TipsService().init(), permanent: true);
  final api = Get.put(ApiClient(httpClient: MockClient(_server)), permanent: true)..token = 't';
  Get.put(AuthService(api), permanent: true).user.value = AppUser.fromJson(_user);
  Get.put(DataChangeService(), permanent: true);
  Get.put(FamilyService(), permanent: true).setStatus(FamilyStatus.fromJson({'role': role, 'members': []}));
  await tester.pumpWidget(GetMaterialApp(theme: AppTheme.lightTheme, home: home));
  await settle(tester);
}

void main() {
  setUpAll(_fonts);

  testWidgets('receipt: review the matches, confirm, and only the ticked items are updated', (tester) async {
    final photo = File('${Directory.systemTemp.path}/receipt_test.jpg')..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0xD9]);
    ImageSource? asked;
    await _start(
      tester,
      ReceiptScanPage(
        picker: (s) async {
          asked = s;
          return photo;
        },
      ),
    );
    expect(find.text('Back from shopping?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('receipt-camera')));
    await settle(tester);
    expect(asked, ImageSource.camera);
    expect(_scanned, 1);
    expect(find.textContaining('Found 2 of your items from FairPrice'), findsOneWidget);
    expect(find.text('Not available → Available'), findsNWidgets(2));
    expect(find.text('NOT IN YOUR LIST (2)'), findsOneWidget);
    expect(find.text('Bananas'), findsOneWidget); // the price is left off
    expect(find.text('Apple'), findsOneWidget); // and the count in front
    expect(find.text('Update 2 items'), findsOneWidget);
    expect(_posted, isEmpty); // scanning alone changes nothing

    // Eggs weren't really bought: untick. Bananas: add them, to the Pantry.
    await tester.tap(find.byKey(const ValueKey('receipt-pick-eggs')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('receipt-new-0')));
    await settle(tester);
    expect(find.text('Add “Bananas” to which group?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('receipt-group-g2')));
    await settle(tester);
    expect(find.text('Add to Pantry · change'), findsOneWidget);
    expect(find.text('Update 2 items'), findsOneWidget);

    // The next new item's group isn't picked in advance (closing the sheet adds nothing).
    await tester.tap(find.byKey(const ValueKey('receipt-new-1')));
    await settle(tester);
    expect(find.text('Add “Apple” to which group?'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsNothing);
    Get.back();
    await settle(tester);
    expect(find.text('Update 2 items'), findsOneWidget);

    // Asked first; "Not yet" changes nothing.
    await tester.tap(find.byKey(const ValueKey('receipt-update')));
    await settle(tester);
    expect(find.text('Update your list?'), findsOneWidget);
    expect(find.text('Nestiy will mark 1 item as available and add 1 new item to your list.'), findsOneWidget);
    await tester.tap(find.text('Not yet'));
    await settle(tester);
    expect(_posted, isEmpty);

    await tester.tap(find.byKey(const ValueKey('receipt-update')));
    await settle(tester);
    await tester.tap(find.text('Update'));
    await settle(tester);
    expect(_posted.map((p) => p.$1), ['receipt_apply', 'item_save']);
    expect(_posted[0].$2, {
      'items': [
        {'id': 'milk', 'quantity': 1},
      ],
    });
    expect(_posted[1].$2, {'groupId': 'g2', 'name': 'Bananas', 'unit': 'pcs', 'lowStockLimit': 1, 'currentStock': 1});
    await done(tester);
  });

  testWidgets('receipt with no groups yet: make the first group right there', (tester) async {
    final photo = File('${Directory.systemTemp.path}/receipt_test2.jpg')..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0xD9]);
    await _start(tester, ReceiptScanPage(picker: (_) async => photo));
    _noGroups = true;
    await tester.tap(find.byKey(const ValueKey('receipt-camera')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('receipt-pick-milk')));
    await tester.tap(find.byKey(const ValueKey('receipt-pick-eggs')));
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('receipt-new-0')));
    await settle(tester);
    expect(find.text('Make your first group'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('receipt-group-new')));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('receipt-group-name')), 'Kitchen');
    await tester.tap(find.text('Make group'));
    await settle(tester);
    expect(_posted.single.$1, 'group_save');
    expect(_posted.single.$2, {'name': 'Kitchen'});
    expect(find.text('Add to Kitchen · change'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('receipt-update')));
    await settle(tester);
    expect(find.text('Nestiy will add 1 new item to your list.'), findsOneWidget);
    await tester.tap(find.text('Update'));
    await settle(tester);
    expect(_posted.last.$1, 'item_save');
    expect(_posted.last.$2, {'groupId': 'gNew', 'name': 'Bananas', 'unit': 'pcs', 'lowStockLimit': 1, 'currentStock': 1});
    await done(tester);
  });

  testWidgets('how long it lasts: the owner changes it', (tester) async {
    final item = ItemModel.fromJson(_itemJson(usage: 7));
    ItemModel? saved;
    await _start(
      tester,
      Scaffold(
        body: Builder(
          builder: (c) => TextButton(onPressed: () async => saved = await showUsageSheet(item), child: const Text('open')),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    expect(find.text('How long does Fresh Milk 2L last?'), findsOneWidget);
    expect(find.textContaining('worked this out from how often you restock'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.byIcon(Icons.add));
    await settle(tester);
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(_posted.single.$1, 'item_usage');
    expect(_posted.single.$2, {'id': 'milk', 'usageDays': 9});
    expect(saved?.usageDaysManual, 9);
    await done(tester);
  });

  testWidgets('how long it lasts: a family member can only look', (tester) async {
    final item = ItemModel.fromJson(_itemJson(usage: 7));
    await _start(
      tester,
      Scaffold(
        body: Builder(
          builder: (c) => TextButton(onPressed: () => showUsageSheet(item), child: const Text('open')),
        ),
      ),
      role: 'member',
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    expect(find.text('About 7 days.'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    expect(find.textContaining('owner or an admin can change'), findsOneWidget);
    await done(tester);
  });

  group('labels and the shopping list', () {
    test('the item from nestiy.com', () {
      final i = ItemModel.fromJson(_itemJson(usage: 7, runningOut: true));
      expect(i.usageDays, 7);
      expect(i.lastFilledAt, _now.subtract(const Duration(days: 3)));
      expect(i.isRunningOut, isTrue);
      expect(i.isNeeded, isTrue); // stock is fine, but it's running out
      final old = ItemModel.fromJson({'id': 'x', 'name': 'Old', 'currentStock': 1, 'lowStockLimit': 1, 'createdAt': 0, 'updatedAt': 0});
      expect(old.usageDays, isNull); // an older website sends none of it
      expect(old.isNeeded, isFalse);
    });

    test('labels', () {
      expect(usageLabel(ItemModel.fromJson(_itemJson())), isNull);
      expect(usageLabel(ItemModel.fromJson(_itemJson(usage: 7))), 'Lasts about 7 days · runs out 27 Nov');
      expect(usageLabel(ItemModel.fromJson(_itemJson(usage: 1))), startsWith('Lasts about 1 day ·'));
      expect(usageLabel(ItemModel.fromJson(_itemJson(usage: 7, runningOut: true))), 'Running out soon');
    });

    test('Shopped: up to the limit, or one more limit for an item only running out', () {
      expect(CategoryLowStockController.shoppedQuantity(ItemModel.fromJson(_itemJson(stock: 0, limit: 2))), 2);
      expect(CategoryLowStockController.shoppedQuantity(ItemModel.fromJson(_itemJson(stock: 3, limit: 2, usage: 7, runningOut: true))), 5);
      expect(CategoryLowStockController.shoppedQuantity(ItemModel.fromJson(_itemJson(stock: 1, limit: 0, usage: 7, runningOut: true))), 2);
    });
  });
}

Future<void> done(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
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
