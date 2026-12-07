import 'package:basket_run/core/constants/app_constants.dart';
import 'package:basket_run/features/checkout/domain/entities/cart_item.dart';
import 'package:basket_run/features/checkout/domain/entities/cart_summary.dart';

abstract final class CartPricingCalculator {
  static CartSummary calculate({
    required List<CartItem> items,
    int? selectedSlotFeeCents,
  }) {
    final itemCount = items.fold<int>(0, (sum, i) => sum + i.quantity);
    final subtotalCents = items.fold<int>(
      0,
      (sum, i) => sum + i.lineTotalCents,
    );

    final meetsMinOrder = subtotalCents >= AppConstants.minOrderCents;
    final amountToMinOrderCents = meetsMinOrder
        ? 0
        : AppConstants.minOrderCents - subtotalCents;

    final qualifiesFreeDelivery =
        subtotalCents >= AppConstants.freeDeliveryThresholdCents;
    final amountToFreeDeliveryCents = qualifiesFreeDelivery
        ? 0
        : AppConstants.freeDeliveryThresholdCents - subtotalCents;

    final freeDeliveryProgress =
        (subtotalCents / AppConstants.freeDeliveryThresholdCents).clamp(
          0.0,
          1.0,
        );

    final baseFee =
        selectedSlotFeeCents ?? AppConstants.standardDeliveryFeeCents;
    final deliveryFeeCents = items.isEmpty || qualifiesFreeDelivery
        ? 0
        : baseFee;

    return CartSummary(
      itemCount: itemCount,
      subtotalCents: subtotalCents,
      deliveryFeeCents: deliveryFeeCents,
      totalCents: subtotalCents + deliveryFeeCents,
      meetsMinOrder: meetsMinOrder,
      amountToMinOrderCents: amountToMinOrderCents,
      qualifiesFreeDelivery: qualifiesFreeDelivery,
      amountToFreeDeliveryCents: amountToFreeDeliveryCents,
      freeDeliveryProgress: freeDeliveryProgress,
    );
  }
}
