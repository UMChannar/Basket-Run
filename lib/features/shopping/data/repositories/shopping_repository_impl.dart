import 'package:basket_run/core/error/guard.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/shopping/data/datasources/shopping_local_data_source.dart';
import 'package:basket_run/features/shopping/domain/entities/category.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';
import 'package:basket_run/features/shopping/domain/repositories/shopping_repository.dart';

final class ShoppingRepositoryImpl implements ShoppingRepository {
  const ShoppingRepositoryImpl(this._local);

  final ShoppingLocalDataSource _local;

  @override
  Future<Result<List<Category>>> getCategories() => guard(() async {
    final models = await _local.getCategories();
    return models.map((m) => m.toEntity()).toList();
  });

  @override
  Future<Result<List<Product>>> getProducts({String? categoryId}) =>
      guard(() async {
        final models = await _local.getProducts(categoryId: categoryId);
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<Result<List<Product>>> searchProducts({
    required String query,
    String? categoryId,
    bool inStockOnly = false,
    bool organicOnly = false,
    int? maxPriceCents,
  }) => guard(() async {
    final models = await _local.searchProducts(
      query: query,
      categoryId: categoryId,
      inStockOnly: inStockOnly,
      organicOnly: organicOnly,
      maxPriceCents: maxPriceCents,
    );
    return models.map((m) => m.toEntity()).toList();
  });

  @override
  Future<Result<Product>> getProductById(String productId) => guard(() async {
    final model = await _local.getProductById(productId);
    return model.toEntity();
  });

  @override
  Future<Result<Product>> findProductByBarcode(String barcode) =>
      guard(() async {
        final model = await _local.findProductByBarcode(barcode);
        return model.toEntity();
      });
}
