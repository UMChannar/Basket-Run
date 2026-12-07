import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/entities/delivery_address.dart';
import 'package:basket_run/features/auth/domain/repositories/address_repository.dart';

class WatchAddresses implements StreamUseCase<List<DeliveryAddress>, NoParams> {
  const WatchAddresses(this._repository);

  final AddressRepository _repository;

  @override
  Stream<Result<List<DeliveryAddress>>> call(NoParams params) =>
      _repository.watchAddresses();
}
