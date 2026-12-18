// Lists never double (a pull-to-refresh and a "load more" at once, or an old answer arriving
// late), and pages reload by themselves when the data changes. Receipt names lose their counts.

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nestiy_mobile_app/api/api_client.dart';
import 'package:nestiy_mobile_app/api/grocery_api.dart';
import 'package:nestiy_mobile_app/modules/groups/controllers/groups_controller.dart';
import 'package:nestiy_mobile_app/shared/services/data_change_service.dart';

var _groups = <Map<String, dynamic>>[];
var _calls = 0;
Completer<void>? _hold;

Future<http.Response> _server(http.Request req) async {
  _calls++;
  if (_hold != null) await _hold!.future;
  final q = req.url.queryParameters;
  final offset = int.parse(q['offset'] ?? '0'), limit = int.parse(q['limit'] ?? '100');
  final page = _groups.skip(offset).take(limit).toList();
  return http.Response(jsonEncode({'ok': true, 'groups': page}), 200, headers: {'content-type': 'application/json'});
}

Map<String, dynamic> _g(String id) => {'id': id, 'name': 'Group $id'};

void main() {
  tearDown(() => Get.deleteAll(force: true));
  setUp(() {
    Get.reset();
    _groups = [_g('kitchen'), _g('baby')];
    _calls = 0;
    _hold = null;
    Get.put(ApiClient(httpClient: MockClient(_server)), permanent: true).token = 't';
    Get.put(DataChangeService(), permanent: true);
  });

  test('pull-to-refresh and load more at the same time: each group once', () async {
    final c = Get.put(GroupsController());
    await pumpEventQueue();
    expect(c.groups.map((g) => g.id), ['kitchen', 'baby']);

    _hold = Completer();
    final refresh = c.refresh();
    final more = c.fetchGroups(loadMore: true); // what the pull's scroll used to start
    _hold!.complete();
    await Future.wait([refresh, more]);
    expect(c.groups.map((g) => g.id), ['kitchen', 'baby']);
  });

  test('an older answer arriving late is dropped', () async {
    final c = Get.put(GroupsController());
    await pumpEventQueue();
    _hold = Completer();
    final old = c.fetchGroups();
    _groups = [_g('kitchen')];
    final newer = c.fetchGroups();
    _hold!.complete();
    await Future.wait([old, newer]);
    expect(c.groups.map((g) => g.id), ['kitchen']);
  });

  test('a change anywhere reloads the list, without a spinner', () async {
    final c = Get.put(GroupsController());
    await pumpEventQueue();
    _groups = [..._groups, _g('pantry')];
    final before = _calls;
    Get.find<DataChangeService>().notifyDataChanged();
    expect(c.isLoading.value, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await pumpEventQueue();
    expect(_calls, before + 1);
    expect(c.groups.map((g) => g.id), ['kitchen', 'baby', 'pantry']);
    expect(c.isLoading.value, isFalse);
  });

  test('receipt names: no count in front, no price after', () {
    expect(ReceiptNewItem.tidy('2 APPLE 1.00'), 'Apple');
    expect(ReceiptNewItem.tidy('3x BANANA 1.50'), 'Banana');
    expect(ReceiptNewItem.tidy('1 STRAWBERRY 2.50'), 'Strawberry');
    expect(ReceiptNewItem.tidy('DARK CHOC 100G'), 'Dark Choc 100G');
    expect(ReceiptNewItem.tidy('7UP 1.5L'), '7UP 1.5L'); // a name that starts with a number stays
    expect(stripCount('2 Apple'), 'Apple');
    expect(stripCount('Pear x2'), 'Pear');
    expect(stripCount('Dark Chocolate'), 'Dark Chocolate');
  });
}
