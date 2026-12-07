import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';
import 'package:basket_run/features/shopping/domain/repositories/shopping_repository.dart';

class GetProducts implements UseCase<List<Product>, String?> {
  const GetProducts(this._repository);

  final ShoppingRepository _repository;

  @override
  Future<Result<List<Product>>> call(String? categoryId) =>
      _repository.getProducts(categoryId: categoryId);
}
