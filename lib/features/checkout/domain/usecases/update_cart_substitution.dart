import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/checkout/domain/repositories/cart_repository.dart';
import 'package:equatable/equatable.dart';

final class UpdateCartSubParams extends Equatable {
  const UpdateCartSubParams({
    required this.cartItemId,
    required this.substitutionPref,
  });

  final String cartItemId;
  final String substitutionPref;

  @override
  List<Object?> get props => [cartItemId, substitutionPref];
}

class UpdateCartSubstitution implements UseCase<void, UpdateCartSubParams> {
  const UpdateCartSubstitution(this._repository);

  final CartRepository _repository;

  @override
  Future<Result<void>> call(UpdateCartSubParams params) =>
      _repository.updateSubstitutionPref(
        cartItemId: params.cartItemId,
        substitutionPref: params.substitutionPref,
      );
}
