import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/repositories/address_repository.dart';

class DeleteAddress implements UseCase<void, String> {
  const DeleteAddress(this._repository);

  final AddressRepository _repository;

  @override
  Future<Result<void>> call(String addressId) =>
      _repository.deleteAddress(addressId);
}
