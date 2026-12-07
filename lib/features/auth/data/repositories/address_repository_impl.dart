import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/guard.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/auth/data/datasources/address_local_data_source.dart';
import 'package:basket_run/features/auth/domain/entities/delivery_address.dart';
import 'package:basket_run/features/auth/domain/repositories/address_repository.dart';

final class AddressRepositoryImpl implements AddressRepository {
  const AddressRepositoryImpl(this._local);

  final AddressLocalDataSource _local;

  @override
  Stream<Result<List<DeliveryAddress>>> watchAddresses() {
    return _local
        .watchAddresses()
        .map<Result<List<DeliveryAddress>>>(
          (models) => Ok(models.map((m) => m.toEntity()).toList()),
        )
        .handleError(
          (_) => const Err<List<DeliveryAddress>>(
            CacheFailure('Unable to load addresses.'),
          ),
        );
  }

  @override
  Future<Result<List<DeliveryAddress>>> getAddresses() => guard(() async {
    final models = await _local.getAddresses();
    return models.map((m) => m.toEntity()).toList();
  });

  @override
  Future<Result<DeliveryAddress>> saveAddress({
    String? id,
    required String label,
    required String street,
    required String city,
    String? notes,
    required bool isDefault,
  }) => guard(() async {
    final model = await _local.saveAddress(
      id: id,
      label: label,
      street: street,
      city: city,
      notes: notes,
      isDefault: isDefault,
    );
    return model.toEntity();
  });

  @override
  Future<Result<void>> setDefaultAddress(String addressId) =>
      guard(() => _local.setDefaultAddress(addressId));

  @override
  Future<Result<void>> deleteAddress(String addressId) =>
      guard(() => _local.deleteAddress(addressId));
}
