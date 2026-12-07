import 'package:basket_run/core/constants/app_constants.dart';
import 'package:basket_run/features/checkout/domain/entities/cart_item.dart';
import 'package:basket_run/features/checkout/domain/services/cart_pricing_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

CartItem _item({required int priceCents, required int qty}) => CartItem(
  id: 'c1',
  productId: 'p1',
  variantId: 'v1',
  productName: 'Avocados',
  variantLabel: '500g',
  icon: '🥑',
  unitPriceCents: priceCents,
  quantity: qty,
  stockQty: 10,
  substitutionPref: 'similar_brand',
);

void main() {
  group('CartPricingCalculator', () {
    test('handles empty cart with zero delivery fee and min order unmet', () {
      final summary = CartPricingCalculator.calculate(items: const []);
      expect(summary.itemCount, 0);
      expect(summary.subtotalCents, 0);
      expect(summary.deliveryFeeCents, 0);
      expect(summary.totalCents, 0);
      expect(summary.meetsMinOrder, isFalse);
      expect(summary.amountToMinOrderCents, AppConstants.minOrderCents);
    });

    test('charges selected slot fee when below free-delivery threshold', () {
      final summary = CartPricingCalculator.calculate(
        items: [_item(priceCents: 1000, qty: 2)], // $20.00
        selectedSlotFeeCents: 299,
      );
      expect(summary.subtotalCents, 2000);
      expect(summary.meetsMinOrder, isTrue);
      expect(summary.qualifiesFreeDelivery, isFalse);
      expect(summary.amountToFreeDeliveryCents, 1500);
      expect(summary.deliveryFeeCents, 299);
      expect(summary.totalCents, 2299);
    });

    test(r'waives delivery fee when subtotal meets $35.00 threshold', () {
      final summary = CartPricingCalculator.calculate(
        items: [_item(priceCents: 1800, qty: 2)], // $36.00
        selectedSlotFeeCents: 399,
      );
      expect(summary.qualifiesFreeDelivery, isTrue);
      expect(summary.deliveryFeeCents, 0);
      expect(summary.totalCents, 3600);
      expect(summary.freeDeliveryProgress, 1.0);
    });
  });
}
