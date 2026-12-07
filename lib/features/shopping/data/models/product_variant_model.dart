import 'package:basket_run/features/shopping/domain/entities/product_variant.dart';

final class ProductVariantModel {
  const ProductVariantModel({
    required this.id,
    required this.productId,
    required this.label,
    required this.subtitle,
    required this.priceCents,
    required this.isDefault,
  });

  factory ProductVariantModel.fromMap(Map<String, Object?> map) {
    return ProductVariantModel(
      id: map['id']! as String,
      productId: map['product_id']! as String,
      label: map['label']! as String,
      subtitle: map['subtitle']! as String,
      priceCents: map['price_cents']! as int,
      isDefault: (map['is_default']! as int) == 1,
    );
  }

  final String id;
  final String productId;
  final String label;
  final String subtitle;
  final int priceCents;
  final bool isDefault;

  ProductVariant toEntity() => ProductVariant(
    id: id,
    productId: productId,
    label: label,
    subtitle: subtitle,
    priceCents: priceCents,
    isDefault: isDefault,
  );
}
