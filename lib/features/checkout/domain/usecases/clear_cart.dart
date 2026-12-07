import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/checkout/domain/repositories/cart_repository.dart';

class ClearCart implements UseCase<void, NoParams> {
  const ClearCart(this._repository);

  final CartRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.clearCart();
}
