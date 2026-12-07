import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/checkout/domain/repositories/cart_repository.dart';
import 'package:equatable/equatable.dart';

final class UpdateCartItemQtyParams extends Equatable {
  const UpdateCartItemQtyParams({
    required this.cartItemId,
    required this.quantity,
  });

  final String cartItemId;
  final int quantity;

  @override
  List<Object?> get props => [cartItemId, quantity];
}

class UpdateCartItemQty implements UseCase<void, UpdateCartItemQtyParams> {
  const UpdateCartItemQty(this._repository);

  final CartRepository _repository;

  @override
  Future<Result<void>> call(UpdateCartItemQtyParams params) => _repository
      .updateQuantity(cartItemId: params.cartItemId, quantity: params.quantity);
}
