import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  const CartItem({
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

  int get lineTotalCents => unitPriceCents * quantity;

  @override
  List<Object?> get props => [
    id,
    productId,
    variantId,
    productName,
    variantLabel,
    icon,
    unitPriceCents,
    quantity,
    stockQty,
    substitutionPref,
  ];
}
