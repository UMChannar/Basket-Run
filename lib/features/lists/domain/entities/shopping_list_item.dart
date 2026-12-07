import 'package:equatable/equatable.dart';

class ShoppingListItem extends Equatable {
  const ShoppingListItem({
    required this.id,
    required this.listId,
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
  final String listId;
  final String productId;
  final String variantId;
  final String productName;
  final String variantLabel;
  final String icon;
  final int unitPriceCents;
  final int quantity;
  final String substitutionPref;

  int get lineTotalCents => unitPriceCents * quantity;

  @override
  List<Object?> get props => [
    id,
    listId,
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
