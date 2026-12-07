import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/checkout/domain/repositories/cart_repository.dart';
import 'package:equatable/equatable.dart';

final class AddToCartParams extends Equatable {
  const AddToCartParams({
    required this.productId,
    required this.variantId,
    this.quantity = 1,
    this.substitutionPref = 'similar_brand',
  });

  final String productId;
  final String variantId;
  final int quantity;
  final String substitutionPref;

  @override
  List<Object?> get props => [productId, variantId, quantity, substitutionPref];
}

class AddToCart implements UseCase<void, AddToCartParams> {
  const AddToCart(this._repository);

  final CartRepository _repository;

  @override
  Future<Result<void>> call(AddToCartParams params) => _repository.addToCart(
    productId: params.productId,
    variantId: params.variantId,
    quantity: params.quantity,
    substitutionPref: params.substitutionPref,
  );
}
