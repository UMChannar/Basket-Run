import 'package:basket_run/features/tracking/domain/entities/order.dart';

final class OrderItemModel {
  const OrderItemModel({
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

  factory OrderItemModel.fromMap(Map<String, Object?> map) {
    return OrderItemModel(
      id: map['id']! as String,
      orderId: map['order_id']! as String,
      productId: map['product_id']! as String,
      variantId: map['variant_id']! as String,
      productName: map['product_name']! as String,
      variantLabel: map['variant_label']! as String,
      icon: map['icon']! as String,
      unitPriceCents: map['unit_price_cents']! as int,
      quantity: map['quantity']! as int,
      substitutionPref: map['substitution_pref']! as String,
    );
  }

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

  OrderItem toEntity() => OrderItem(
    id: id,
    orderId: orderId,
    productId: productId,
    variantId: variantId,
    productName: productName,
    variantLabel: variantLabel,
    icon: icon,
    unitPriceCents: unitPriceCents,
    quantity: quantity,
    substitutionPref: substitutionPref,
  );
}

final class OrderModel {
  const OrderModel({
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
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  factory OrderModel.fromMap(
    Map<String, Object?> map,
    List<OrderItemModel> items,
  ) {
    return OrderModel(
      id: map['id']! as String,
      orderNumber: map['order_number']! as String,
      status: map['status']! as String,
      addressSnapshot: map['address_snapshot']! as String,
      slotDate: map['slot_date']! as String,
      slotWindow: map['slot_window']! as String,
      paymentMethod: map['payment_method']! as String,
      subtotalCents: map['subtotal_cents']! as int,
      deliveryFeeCents: map['delivery_fee_cents']! as int,
      totalCents: map['total_cents']! as int,
      shopperNote: map['shopper_note'] as String?,
      items: items,
      createdAtMs: map['created_at']! as int,
      updatedAtMs: map['updated_at']! as int,
    );
  }

  final String id;
  final String orderNumber;
  final String status;
  final String addressSnapshot;
  final String slotDate;
  final String slotWindow;
  final String paymentMethod;
  final int subtotalCents;
  final int deliveryFeeCents;
  final int totalCents;
  final String? shopperNote;
  final List<OrderItemModel> items;
  final int createdAtMs;
  final int updatedAtMs;

  GroceryOrder toEntity() => GroceryOrder(
    id: id,
    orderNumber: orderNumber,
    status: OrderStatus.fromDb(status),
    addressSnapshot: addressSnapshot,
    slotDate: slotDate,
    slotWindow: slotWindow,
    paymentMethod: paymentMethod,
    subtotalCents: subtotalCents,
    deliveryFeeCents: deliveryFeeCents,
    totalCents: totalCents,
    shopperNote: shopperNote,
    items: items.map((i) => i.toEntity()).toList(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMs, isUtc: true),
  );
}
