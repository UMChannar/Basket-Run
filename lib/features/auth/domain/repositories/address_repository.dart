import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/auth/domain/entities/delivery_address.dart';

abstract interface class AddressRepository {
  Stream<Result<List<DeliveryAddress>>> watchAddresses();
  Future<Result<List<DeliveryAddress>>> getAddresses();
  Future<Result<DeliveryAddress>> saveAddress({
    String? id,
    required String label,
    required String street,
    required String city,
    String? notes,
    required bool isDefault,
  });
  Future<Result<void>> setDefaultAddress(String addressId);
  Future<Result<void>> deleteAddress(String addressId);
}
