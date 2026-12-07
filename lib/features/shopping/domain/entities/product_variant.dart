import 'package:equatable/equatable.dart';

class ProductVariant extends Equatable {
  const ProductVariant({
    required this.id,
    required this.productId,
    required this.label,
    required this.subtitle,
    required this.priceCents,
    required this.isDefault,
  });

  final String id;
  final String productId;
  final String label;
  final String subtitle;
  final int priceCents;
  final bool isDefault;

  @override
  List<Object?> get props => [
    id,
    productId,
    label,
    subtitle,
    priceCents,
    isDefault,
  ];
}
