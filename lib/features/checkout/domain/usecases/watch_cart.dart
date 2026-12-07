import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/checkout/domain/entities/cart_item.dart';
import 'package:basket_run/features/checkout/domain/repositories/cart_repository.dart';

class WatchCart implements StreamUseCase<List<CartItem>, NoParams> {
  const WatchCart(this._repository);

  final CartRepository _repository;

  @override
  Stream<Result<List<CartItem>>> call(NoParams params) =>
      _repository.watchCart();
}
