// The last stocked date on items, and the restock numbers from nestiy.com's stock history.

import 'package:flutter_test/flutter_test.dart';
import 'package:nestiy_mobile_app/api/grocery_api.dart';
import 'package:nestiy_mobile_app/modules/category_low_stock/controllers/category_low_stock_controller.dart';
import 'package:nestiy_mobile_app/modules/items/models/item_model.dart';
import 'package:nestiy_mobile_app/modules/items/widgets/usage_sheet.dart';

ItemModel _item(DateTime? filled) => ItemModel.fromJson({
  'id': 'm',
  'name': 'Milk',
  'currentStock': 1,
  'lowStockLimit': 1,
  'lastFilledAt': filled?.millisecondsSinceEpoch,
  'createdAt': 0,
  'updatedAt': 0,
});

void main() {
  final now = DateTime(2026, 12, 6, 10);

  test('last stocked: today, yesterday, a date, a date in another year, never', () {
    expect(lastStockedLabel(_item(DateTime(2026, 12, 6, 8)), now: now), 'Last stocked today');
    expect(lastStockedLabel(_item(DateTime(2026, 12, 5, 23)), now: now), 'Last stocked yesterday');
    expect(lastStockedLabel(_item(DateTime(2026, 11, 22, 9)), now: now), 'Last stocked 22 Nov');
    expect(lastStockedLabel(_item(DateTime(2025, 12, 30)), now: now), 'Last stocked 30 Dec 2025');
    expect(lastStockedLabel(_item(null), now: now), isNull);
  });

  test('stock history: restocks per day (website v147), none from an older website', () {
    final d = StockDay.fromJson({'date': '2026-12-06', 'total': 4, 'inStock': 3, 'percent': 75, 'restocked': 2});
    expect(d.restocked, 2);
    expect(d.inStock, 3);
    expect(StockDay.fromJson({'date': '2026-12-06', 'percent': null}).restocked, isNull);
  });

  test('the shopping list offers All first', () {
    final c = CategoryLowStockController();
    expect(c.choices.first.id, CategoryLowStockController.allGroupId);
    expect(c.choices.first.name, 'All');
  });
}
