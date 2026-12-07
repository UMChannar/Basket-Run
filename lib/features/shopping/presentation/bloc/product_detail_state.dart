import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';
import 'package:basket_run/features/shopping/domain/entities/product_variant.dart';
import 'package:equatable/equatable.dart';

enum ProductDetailStatus { initial, loading, success, failure }

final class ProductDetailState extends Equatable {
  const ProductDetailState({
    this.status = ProductDetailStatus.initial,
    this.product,
    this.selectedVariant,
    this.quantity = 1,
    this.substitutionPref = 'similar_brand',
    this.failure,
  });

  final ProductDetailStatus status;
  final Product? product;
  final ProductVariant? selectedVariant;
  final int quantity;
  final String substitutionPref;
  final Failure? failure;

  int get lineTotalCents => (selectedVariant?.priceCents ?? 0) * quantity;

  ProductDetailState copyWith({
    ProductDetailStatus? status,
    Product? product,
    ProductVariant? selectedVariant,
    int? quantity,
    String? substitutionPref,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ProductDetailState(
      status: status ?? this.status,
      product: product ?? this.product,
      selectedVariant: selectedVariant ?? this.selectedVariant,
      quantity: quantity ?? this.quantity,
      substitutionPref: substitutionPref ?? this.substitutionPref,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    product,
    selectedVariant,
    quantity,
    substitutionPref,
    failure,
  ];
}
