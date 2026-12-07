import 'package:basket_run/features/lists/domain/entities/shopping_list_item.dart';
import 'package:equatable/equatable.dart';

class ShoppingList extends Equatable {
  const ShoppingList({
    required this.id,
    required this.name,
    required this.icon,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String icon;
  final List<ShoppingListItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get totalCents =>
      items.fold<int>(0, (sum, item) => sum + item.lineTotalCents);

  @override
  List<Object?> get props => [id, name, icon, items, createdAt, updatedAt];
}
