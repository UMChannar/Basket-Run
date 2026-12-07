import 'package:basket_run/features/lists/domain/entities/shopping_list.dart';
import 'package:basket_run/features/lists/domain/entities/shopping_list_item.dart';

final class ShoppingListItemModel {
  const ShoppingListItemModel({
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

  factory ShoppingListItemModel.fromJoinedMap(Map<String, Object?> map) {
    return ShoppingListItemModel(
      id: map['id']! as String,
      listId: map['list_id']! as String,
      productId: map['product_id']! as String,
      variantId: map['variant_id']! as String,
      productName: map['product_name']! as String,
      variantLabel: map['variant_label']! as String,
      icon: map['icon']! as String,
      unitPriceCents: map['price_cents']! as int,
      quantity: map['quantity']! as int,
      substitutionPref: map['substitution_pref']! as String,
    );
  }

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

  ShoppingListItem toEntity() => ShoppingListItem(
    id: id,
    listId: listId,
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

final class ShoppingListModel {
  const ShoppingListModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.items,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  factory ShoppingListModel.fromMap(
    Map<String, Object?> map,
    List<ShoppingListItemModel> items,
  ) {
    return ShoppingListModel(
      id: map['id']! as String,
      name: map['name']! as String,
      icon: map['icon']! as String,
      items: items,
      createdAtMs: map['created_at']! as int,
      updatedAtMs: map['updated_at']! as int,
    );
  }

  final String id;
  final String name;
  final String icon;
  final List<ShoppingListItemModel> items;
  final int createdAtMs;
  final int updatedAtMs;

  ShoppingList toEntity() => ShoppingList(
    id: id,
    name: name,
    icon: icon,
    items: items.map((i) => i.toEntity()).toList(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMs, isUtc: true),
  );
}
