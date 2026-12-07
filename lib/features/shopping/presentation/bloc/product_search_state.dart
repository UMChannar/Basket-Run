import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';
import 'package:equatable/equatable.dart';

enum ProductSearchStatus { initial, loading, success, empty, failure }

final class ProductSearchState extends Equatable {
  const ProductSearchState({
    this.status = ProductSearchStatus.initial,
    this.query = '',
    this.categoryId,
    this.inStockOnly = false,
    this.organicOnly = false,
    this.underFiveOnly = false,
    this.products = const [],
    this.failure,
  });

  final ProductSearchStatus status;
  final String query;
  final String? categoryId;
  final bool inStockOnly;
  final bool organicOnly;
  final bool underFiveOnly;
  final List<Product> products;
  final Failure? failure;

  ProductSearchState copyWith({
    ProductSearchStatus? status,
    String? query,
    String? categoryId,
    bool clearCategory = false,
    bool? inStockOnly,
    bool? organicOnly,
    bool? underFiveOnly,
    List<Product>? products,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ProductSearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      inStockOnly: inStockOnly ?? this.inStockOnly,
      organicOnly: organicOnly ?? this.organicOnly,
      underFiveOnly: underFiveOnly ?? this.underFiveOnly,
      products: products ?? this.products,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    query,
    categoryId,
    inStockOnly,
    organicOnly,
    underFiveOnly,
    products,
    failure,
  ];
}
