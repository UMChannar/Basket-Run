import 'package:equatable/equatable.dart';

enum OrderStatus {
  placed,
  confirmed,
  packing,
  outForDelivery,
  delivered;

  static OrderStatus fromDb(String raw) => switch (raw) {
    'confirmed' => OrderStatus.confirmed,
    'packing' => OrderStatus.packing,
    'out_for_delivery' => OrderStatus.outForDelivery,
    'delivered' => OrderStatus.delivered,
    _ => OrderStatus.placed,
  };

  String get dbValue => switch (this) {
    OrderStatus.placed => 'placed',
    OrderStatus.confirmed => 'confirmed',
    OrderStatus.packing => 'packing',
    OrderStatus.outForDelivery => 'out_for_delivery',
    OrderStatus.delivered => 'delivered',
  };

  OrderStatus? get next => switch (this) {
    OrderStatus.placed => OrderStatus.confirmed,
    OrderStatus.confirmed => OrderStatus.packing,
    OrderStatus.packing => OrderStatus.outForDelivery,
    OrderStatus.outForDelivery => OrderStatus.delivered,
    OrderStatus.delivered => null,
  };

  bool get isActive => this != OrderStatus.delivered;
}

class OrderItem extends Equatable {
  const OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.variantId,
    required this.productName,
    required this.variantLabel,
    required this.icon,
    required this.unitPriceCents,
    required this.quantity,
    required this.substitutionPref,
  });

  final String id;
  final String orderId;
  final String productId;
  final String variantId;
  final String productName;
  final String variantLabel;
  final String icon;
  final int unitPriceCents;
  final int quantity;
  final String substitutionPref;

  @override
  List<Object?> get props => [
    id,
    orderId,
    productId,
    variantId,
    productName,
    variantLabel,
    icon,
    unitPriceCents,
    quantity,
    substitutionPref,
  ];
}

class GroceryOrder extends Equatable {
  const GroceryOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.addressSnapshot,
    required this.slotDate,
    required this.slotWindow,
    required this.paymentMethod,
    required this.subtotalCents,
    required this.deliveryFeeCents,
    required this.totalCents,
    this.shopperNote,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String orderNumber;
  final OrderStatus status;
  final String addressSnapshot;
  final String slotDate;
  final String slotWindow;
  final String paymentMethod;
  final int subtotalCents;
  final int deliveryFeeCents;
  final int totalCents;
  final String? shopperNote;
  final List<OrderItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get totalItemCount => items.fold<int>(0, (sum, i) => sum + i.quantity);

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    status,
    addressSnapshot,
    slotDate,
    slotWindow,
    paymentMethod,
    subtotalCents,
    deliveryFeeCents,
    totalCents,
    shopperNote,
    items,
    createdAt,
    updatedAt,
  ];
}
