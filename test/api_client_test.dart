import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nestiy_mobile_app/api/api_client.dart';
import 'package:nestiy_mobile_app/modules/finance/models/finance_group_model.dart';
import 'package:nestiy_mobile_app/modules/finance_items/models/finance_item_model.dart';
import 'package:nestiy_mobile_app/modules/items/models/item_model.dart';

void main() {
  group('ApiClient', () {
    test('sends the app headers and the sign-in token', () async {
      late http.Request sent;
      final api = ApiClient(
        httpClient: MockClient((req) async {
          sent = req;
          return http.Response(jsonEncode({'ok': true, 'value': 1}), 200);
        }),
      )..token = 'tok123';

      final res = await api.post('grocery', 'item_save', {'name': 'Milk'});

      expect(res['value'], 1);
      expect(sent.url.path, '/api/grocery.php');
      expect(sent.url.queryParameters['action'], 'item_save');
      expect(sent.headers['X-Requested-With'], 'NestiyApp');
      expect(sent.headers['X-Nestiy-Token'], 'tok123');
      expect(jsonDecode(sent.body), {'name': 'Milk'});
    });

    test('turns an error answer into ApiException with its code', () async {
      final api = ApiClient(
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({'ok': false, 'error': 'Please confirm.', 'code': 'confirm_link', 'email': 'a@b.c'}),
            409,
          ),
        ),
      );

      await expectLater(
        api.post('auth', 'firebase'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 'confirm_link')
              .having((e) => e.status, 'status', 409)
              .having((e) => e.data?['email'], 'email', 'a@b.c'),
        ),
      );
    });

    test('reports a 401 once signed in', () async {
      var told = 0;
      final api =
          ApiClient(
              httpClient: MockClient((_) async => http.Response(jsonEncode({'ok': false, 'error': 'Please sign in.'}), 401)),
            )
            ..token = 'old'
            ..onUnauthorized = () => told++;

      await expectLater(api.get('auth', 'me'), throwsA(isA<ApiException>().having((e) => e.isUnauthorized, '401', true)));
      expect(told, 1);
    });

    test('a page that is not JSON counts as the site being unavailable', () async {
      final api = ApiClient(httpClient: MockClient((_) async => http.Response('<html>Error</html>', 500)));

      await expectLater(api.get('grocery', 'groups'), throwsA(isA<ApiException>().having((e) => e.offline, 'offline', true)));
    });

    test('an old website without the action asks for the update', () async {
      final api = ApiClient(
        httpClient: MockClient((_) async => http.Response(jsonEncode({'ok': false, 'error': 'Unknown action.'}), 404)),
      );

      await expectLater(
        api.get('finance', 'rules'),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', contains('latest update'))),
      );
    });
  });

  group('models from nestiy.com', () {
    test('grocery item', () {
      final item = ItemModel.fromJson({
        'id': 'abc',
        'name': 'Milk',
        'groupId': 'g1',
        'currentStock': 1,
        'lowStockLimit': 2,
        'isLowStock': true,
        'imageUrl': '/api/photos.php?action=get&id=p1',
        'thumbUrl': '/api/photos.php?action=get&id=p1&size=thumb',
        'photoId': 'p1',
        'createdAt': 1700000000000,
        'updatedAt': 1700000000000,
      });
      expect(item.nameLowercase, 'milk');
      expect(item.isLowStock, isTrue);
      expect(item.imageUrl, startsWith('https://'));
      expect(item.imageUrl, endsWith('/api/photos.php?action=get&id=p1'));
      expect(item.photoId, 'p1');
      expect(item.listImageUrl, endsWith('&size=thumb'));
      expect(item.viewImageUrl, item.imageUrl); // no large copy sent: the original
    });

    test('finance transaction', () {
      final item = FinanceItemModel.fromJson({
        'id': 't1',
        'itemCode': 'FTX-ABCD-1234',
        'type': 'income',
        'groupId': 'g1',
        'currency': 'SGD',
        'amount': 12,
        'date': 1700000000000,
        'isRecurring': true,
        'recurringFrequency': 'weekly',
        'billUrl': null,
      });
      expect(item.type, FinanceGroupType.income);
      expect(item.amount, 12.0);
      expect(item.recurringFrequency, BudgetResetFrequency.weekly);
      expect(item.date, DateTime.fromMillisecondsSinceEpoch(1700000000000));
      expect(item.billUrl, isNull);
    });
  });
}
