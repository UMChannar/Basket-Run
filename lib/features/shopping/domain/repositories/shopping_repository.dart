import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/shopping/domain/entities/category.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';

abstract interface class ShoppingRepository {
  Future<Result<List<Category>>> getCategories();
  Future<Result<List<Product>>> getProducts({String? categoryId});
  Future<Result<List<Product>>> searchProducts({
    required String query,
    String? categoryId,
    bool inStockOnly = false,
    bool organicOnly = false,
    int? maxPriceCents,
  });
  Future<Result<Product>> getProductById(String productId);
  Future<Result<Product>> findProductByBarcode(String barcode);
}
