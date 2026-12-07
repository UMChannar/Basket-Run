import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/features/shopping/domain/entities/category.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';
import 'package:equatable/equatable.dart';

enum ShopHomeStatus { initial, loading, success, empty, failure }

final class ShopHomeState extends Equatable {
  const ShopHomeState({
    this.status = ShopHomeStatus.initial,
    this.categories = const [],
    this.products = const [],
    this.failure,
  });

  final ShopHomeStatus status;
  final List<Category> categories;
  final List<Product> products;
  final Failure? failure;

  ShopHomeState copyWith({
    ShopHomeStatus? status,
    List<Category>? categories,
    List<Product>? products,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ShopHomeState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      products: products ?? this.products,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, categories, products, failure];
}
