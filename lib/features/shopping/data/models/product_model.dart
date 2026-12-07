import 'package:basket_run/features/shopping/data/models/product_variant_model.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';

final class ProductModel {
  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.icon,
    required this.barcode,
    required this.rating,
    required this.reviewCount,
    required this.stockQty,
    required this.isOrganic,
    required this.variants,
  });

  factory ProductModel.fromMap(
    Map<String, Object?> map,
    List<ProductVariantModel> variants,
  ) {
    return ProductModel(
      id: map['id']! as String,
      categoryId: map['category_id']! as String,
      name: map['name']! as String,
      description: map['description']! as String,
      icon: map['icon']! as String,
      barcode: map['barcode']! as String,
      rating: (map['rating']! as num).toDouble(),
      reviewCount: map['review_count']! as int,
      stockQty: map['stock_qty']! as int,
      isOrganic: (map['is_organic']! as int) == 1,
      variants: variants,
    );
  }

  final String id;
  final String categoryId;
  final String name;
  final String description;
  final String icon;
  final String barcode;
  final double rating;
  final int reviewCount;
  final int stockQty;
  final bool isOrganic;
  final List<ProductVariantModel> variants;

  Product toEntity() => Product(
    id: id,
    categoryId: categoryId,
    name: name,
    description: description,
    icon: icon,
    barcode: barcode,
    rating: rating,
    reviewCount: reviewCount,
    stockQty: stockQty,
    isOrganic: isOrganic,
    variants: variants.map((v) => v.toEntity()).toList(),
  );
}
