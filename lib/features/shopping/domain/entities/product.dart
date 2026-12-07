import 'package:basket_run/features/shopping/domain/entities/product_variant.dart';
import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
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
  final List<ProductVariant> variants;

  ProductVariant get defaultVariant {
    for (final v in variants) {
      if (v.isDefault) return v;
    }
    return variants.first;
  }

  @override
  List<Object?> get props => [
    id,
    categoryId,
    name,
    description,
    icon,
    barcode,
    rating,
    reviewCount,
    stockQty,
    isOrganic,
    variants,
  ];
}
