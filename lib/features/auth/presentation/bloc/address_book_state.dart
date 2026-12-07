import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/features/auth/domain/entities/delivery_address.dart';
import 'package:equatable/equatable.dart';

enum AddressBookStatus { initial, loading, success, empty, failure }

final class AddressBookState extends Equatable {
  const AddressBookState({
    this.status = AddressBookStatus.initial,
    this.addresses = const [],
    this.failure,
  });

  final AddressBookStatus status;
  final List<DeliveryAddress> addresses;
  final Failure? failure;

  DeliveryAddress? get defaultAddress {
    for (final a in addresses) {
      if (a.isDefault) return a;
    }
    return addresses.isNotEmpty ? addresses.first : null;
  }

  AddressBookState copyWith({
    AddressBookStatus? status,
    List<DeliveryAddress>? addresses,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return AddressBookState(
      status: status ?? this.status,
      addresses: addresses ?? this.addresses,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, addresses, failure];
}
