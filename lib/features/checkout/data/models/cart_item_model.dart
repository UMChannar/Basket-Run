import 'package:basket_run/features/checkout/domain/entities/cart_item.dart';

final class CartItemModel {
  const CartItemModel({
    required this.id,
    required this.productId,
    required this.variantId,
    required this.productName,
    required this.variantLabel,
    required this.icon,
    required this.unitPriceCents,
    required this.quantity,
    required this.stockQty,
    required this.substitutionPref,
  });

  factory CartItemModel.fromJoinedMap(Map<String, Object?> map) {
    return CartItemModel(
      id: map['id']! as String,
      productId: map['product_id']! as String,
      variantId: map['variant_id']! as String,
      productName: map['product_name']! as String,
      variantLabel: map['variant_label']! as String,
      icon: map['icon']! as String,
      unitPriceCents: map['price_cents']! as int,
      quantity: map['quantity']! as int,
      stockQty: map['stock_qty']! as int,
      substitutionPref: map['substitution_pref']! as String,
    );
  }

  final String id;
  final String productId;
  final String variantId;
  final String productName;
  final String variantLabel;
  final String icon;
  final int unitPriceCents;
  final int quantity;
  final int stockQty;
  final String substitutionPref;

  CartItem toEntity() => CartItem(
    id: id,
    productId: productId,
    variantId: variantId,
    productName: productName,
    variantLabel: variantLabel,
    icon: icon,
    unitPriceCents: unitPriceCents,
    quantity: quantity,
    stockQty: stockQty,
    substitutionPref: substitutionPref,
  );
}
