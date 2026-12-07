import 'package:basket_run/features/shopping/domain/entities/category.dart';

final class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.sortOrder,
  });

  factory CategoryModel.fromMap(Map<String, Object?> map) {
    return CategoryModel(
      id: map['id']! as String,
      name: map['name']! as String,
      icon: map['icon']! as String,
      sortOrder: map['sort_order']! as int,
    );
  }

  final String id;
  final String name;
  final String icon;
  final int sortOrder;

  Category toEntity() =>
      Category(id: id, name: name, icon: icon, sortOrder: sortOrder);
}
