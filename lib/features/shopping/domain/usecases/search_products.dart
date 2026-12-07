import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';
import 'package:basket_run/features/shopping/domain/repositories/shopping_repository.dart';
import 'package:equatable/equatable.dart';

final class SearchProductsParams extends Equatable {
  const SearchProductsParams({
    this.query = '',
    this.categoryId,
    this.inStockOnly = false,
    this.organicOnly = false,
    this.maxPriceCents,
  });

  final String query;
  final String? categoryId;
  final bool inStockOnly;
  final bool organicOnly;
  final int? maxPriceCents;

  @override
  List<Object?> get props => [
    query,
    categoryId,
    inStockOnly,
    organicOnly,
    maxPriceCents,
  ];
}

class SearchProducts implements UseCase<List<Product>, SearchProductsParams> {
  const SearchProducts(this._repository);

  final ShoppingRepository _repository;

  @override
  Future<Result<List<Product>>> call(SearchProductsParams params) =>
      _repository.searchProducts(
        query: params.query,
        categoryId: params.categoryId,
        inStockOnly: params.inStockOnly,
        organicOnly: params.organicOnly,
        maxPriceCents: params.maxPriceCents,
      );
}
