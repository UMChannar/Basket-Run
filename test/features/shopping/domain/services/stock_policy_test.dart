import 'package:basket_run/features/shopping/domain/services/stock_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StockPolicy', () {
    test('statusFor classifies outOfStock, lowStock, and inStock', () {
      expect(StockPolicy.statusFor(-1), StockStatus.outOfStock);
      expect(StockPolicy.statusFor(0), StockStatus.outOfStock);
      expect(StockPolicy.statusFor(1), StockStatus.lowStock);
      expect(StockPolicy.statusFor(5), StockStatus.lowStock);
      expect(StockPolicy.statusFor(6), StockStatus.inStock);
    });

    test('canFulfill validates requested quantity against stock', () {
      expect(StockPolicy.canFulfill(stockQty: 0, requestedQty: 1), isFalse);
      expect(StockPolicy.canFulfill(stockQty: 3, requestedQty: 4), isFalse);
      expect(StockPolicy.canFulfill(stockQty: 3, requestedQty: 0), isFalse);
      expect(StockPolicy.canFulfill(stockQty: 3, requestedQty: 3), isTrue);
    });

    test('clampQuantity clamps to [1, stockQty] or 0 when out of stock', () {
      expect(StockPolicy.clampQuantity(stockQty: 0, requestedQty: 2), 0);
      expect(StockPolicy.clampQuantity(stockQty: 5, requestedQty: 0), 1);
      expect(StockPolicy.clampQuantity(stockQty: 5, requestedQty: 9), 5);
      expect(StockPolicy.clampQuantity(stockQty: 5, requestedQty: 3), 3);
    });
  });
}
