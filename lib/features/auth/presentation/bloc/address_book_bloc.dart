import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/entities/delivery_address.dart';
import 'package:basket_run/features/auth/domain/usecases/delete_address.dart';
import 'package:basket_run/features/auth/domain/usecases/save_address.dart';
import 'package:basket_run/features/auth/domain/usecases/set_default_address.dart';
import 'package:basket_run/features/auth/domain/usecases/watch_addresses.dart';
import 'package:basket_run/features/auth/presentation/bloc/address_book_event.dart';
import 'package:basket_run/features/auth/presentation/bloc/address_book_state.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddressBookBloc extends Bloc<AddressBookEvent, AddressBookState> {
  AddressBookBloc({
    required this._watchAddresses,
    required this._saveAddress,
    required this._setDefaultAddress,
    required this._deleteAddress,
  }) : super(const AddressBookState()) {
    on<AddressBookStarted>(_onStarted, transformer: restartable());
    on<AddressSaved>(_onSaved, transformer: droppable());
    on<AddressDefaultSelected>(_onDefaultSelected, transformer: droppable());
    on<AddressDeleted>(_onDeleted, transformer: droppable());
  }

  final WatchAddresses _watchAddresses;
  final SaveAddress _saveAddress;
  final SetDefaultAddress _setDefaultAddress;
  final DeleteAddress _deleteAddress;

  Future<void> _onStarted(
    AddressBookStarted event,
    Emitter<AddressBookState> emit,
  ) async {
    emit(state.copyWith(status: AddressBookStatus.loading, clearFailure: true));
    await emit.forEach<Result<List<DeliveryAddress>>>(
      _watchAddresses(const NoParams()),
      onData: (result) => switch (result) {
        Ok(:final value) => state.copyWith(
          status: value.isEmpty
              ? AddressBookStatus.empty
              : AddressBookStatus.success,
          addresses: value,
          clearFailure: true,
        ),
        Err(:final failure) => state.copyWith(
          status: AddressBookStatus.failure,
          failure: failure,
        ),
      },
    );
  }

  Future<void> _onSaved(
    AddressSaved event,
    Emitter<AddressBookState> emit,
  ) async {
    final result = await _saveAddress(
      SaveAddressParams(
        id: event.id,
        label: event.label,
        street: event.street,
        city: event.city,
        notes: event.notes,
        isDefault: event.isDefault,
      ),
    );
    if (result case Err(:final failure)) {
      emit(state.copyWith(status: AddressBookStatus.failure, failure: failure));
    }
  }

  Future<void> _onDefaultSelected(
    AddressDefaultSelected event,
    Emitter<AddressBookState> emit,
  ) async {
    final result = await _setDefaultAddress(event.addressId);
    if (result case Err(:final failure)) {
      emit(state.copyWith(status: AddressBookStatus.failure, failure: failure));
    }
  }

  Future<void> _onDeleted(
    AddressDeleted event,
    Emitter<AddressBookState> emit,
  ) async {
    final result = await _deleteAddress(event.addressId);
    if (result case Err(:final failure)) {
      emit(state.copyWith(status: AddressBookStatus.failure, failure: failure));
    }
  }
}
