import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/checkout/domain/repositories/cart_repository.dart';

class RemoveCartItem implements UseCase<void, String> {
  const RemoveCartItem(this._repository);

  final CartRepository _repository;

  @override
  Future<Result<void>> call(String cartItemId) =>
      _repository.removeItem(cartItemId);
}
