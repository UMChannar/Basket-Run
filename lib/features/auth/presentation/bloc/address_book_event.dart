import 'package:equatable/equatable.dart';

sealed class AddressBookEvent extends Equatable {
  const AddressBookEvent();

  @override
  List<Object?> get props => [];
}

final class AddressBookStarted extends AddressBookEvent {
  const AddressBookStarted();
}

final class AddressSaved extends AddressBookEvent {
  const AddressSaved({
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

final class AddressDefaultSelected extends AddressBookEvent {
  const AddressDefaultSelected(this.addressId);

  final String addressId;

  @override
  List<Object?> get props => [addressId];
}

final class AddressDeleted extends AddressBookEvent {
  const AddressDeleted(this.addressId);

  final String addressId;

  @override
  List<Object?> get props => [addressId];
}
