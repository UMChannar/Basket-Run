import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';
import 'package:basket_run/features/shopping/domain/repositories/shopping_repository.dart';

class FindProductByBarcode implements UseCase<Product, String> {
  const FindProductByBarcode(this._repository);

  final ShoppingRepository _repository;

  @override
  Future<Result<Product>> call(String barcode) =>
      _repository.findProductByBarcode(barcode);
}
