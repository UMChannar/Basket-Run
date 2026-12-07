import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/entities/delivery_address.dart';
import 'package:basket_run/features/auth/domain/repositories/address_repository.dart';
import 'package:equatable/equatable.dart';

final class SaveAddressParams extends Equatable {
  const SaveAddressParams({
    this.id,
    required this.label,
    required this.street,
    required this.city,
    this.notes,
    required this.isDefault,
  });

  final String? id;
  final String label;
  final String street;
  final String city;
  final String? notes;
  final bool isDefault;

  @override
  List<Object?> get props => [id, label, street, city, notes, isDefault];
}

class SaveAddress implements UseCase<DeliveryAddress, SaveAddressParams> {
  const SaveAddress(this._repository);

  final AddressRepository _repository;

  @override
  Future<Result<DeliveryAddress>> call(SaveAddressParams params) =>
      _repository.saveAddress(
        id: params.id,
        label: params.label,
        street: params.street,
        city: params.city,
        notes: params.notes,
        isDefault: params.isDefault,
      );
}
