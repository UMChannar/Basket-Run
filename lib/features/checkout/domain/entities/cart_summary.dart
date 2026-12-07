import 'package:equatable/equatable.dart';

class CartSummary extends Equatable {
  const CartSummary({
    required this.itemCount,
    required this.subtotalCents,
    required this.deliveryFeeCents,
    required this.totalCents,
    required this.meetsMinOrder,
    required this.amountToMinOrderCents,
    required this.qualifiesFreeDelivery,
    required this.amountToFreeDeliveryCents,
    required this.freeDeliveryProgress,
  });

  final int itemCount;
  final int subtotalCents;
  final int deliveryFeeCents;
  final int totalCents;
  final bool meetsMinOrder;
  final int amountToMinOrderCents;
  final bool qualifiesFreeDelivery;
  final int amountToFreeDeliveryCents;
  final double freeDeliveryProgress;

  @override
  List<Object?> get props => [
    itemCount,
    subtotalCents,
    deliveryFeeCents,
    totalCents,
    meetsMinOrder,
    amountToMinOrderCents,
    qualifiesFreeDelivery,
    amountToFreeDeliveryCents,
    freeDeliveryProgress,
  ];
}
