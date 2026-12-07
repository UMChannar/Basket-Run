import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/entities/delivery_address.dart';
import 'package:basket_run/features/auth/domain/usecases/delete_address.dart';
import 'package:basket_run/features/auth/domain/usecases/save_address.dart';
import 'package:basket_run/features/auth/domain/usecases/set_default_address.dart';
import 'package:basket_run/features/auth/domain/usecases/watch_addresses.dart';
import 'package:basket_run/features/auth/presentation/bloc/address_book_bloc.dart';
import 'package:basket_run/features/auth/presentation/bloc/address_book_event.dart';
import 'package:basket_run/features/auth/presentation/bloc/address_book_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWatchAddresses extends Mock implements WatchAddresses {}

class _MockSaveAddress extends Mock implements SaveAddress {}

class _MockSetDefaultAddress extends Mock implements SetDefaultAddress {}

class _MockDeleteAddress extends Mock implements DeleteAddress {}

void main() {
  late _MockWatchAddresses watchAddresses;
  late _MockSaveAddress saveAddress;
  late _MockSetDefaultAddress setDefaultAddress;
  late _MockDeleteAddress deleteAddress;

  final home = DeliveryAddress(
    id: 'addr_home',
    userId: 'user_demo_001',
    label: 'Home',
    street: '742 Evergreen Terrace',
    city: 'San Francisco',
    isDefault: true,
    createdAt: DateTime.utc(2026, 12, 1),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    watchAddresses = _MockWatchAddresses();
    saveAddress = _MockSaveAddress();
    setDefaultAddress = _MockSetDefaultAddress();
    deleteAddress = _MockDeleteAddress();
  });

  blocTest<AddressBookBloc, AddressBookState>(
    'emits loading then success when addresses stream emits items',
    setUp: () {
      when(() => watchAddresses(any()))
          .thenAnswer((_) => Stream.value(Ok([home])));
    },
    build: () => AddressBookBloc(
      watchAddresses: watchAddresses,
      saveAddress: saveAddress,
      setDefaultAddress: setDefaultAddress,
      deleteAddress: deleteAddress,
    ),
    act: (bloc) => bloc.add(const AddressBookStarted()),
    expect: () => [
      const AddressBookState(status: AddressBookStatus.loading),
      AddressBookState(status: AddressBookStatus.success, addresses: [home]),
    ],
  );

  blocTest<AddressBookBloc, AddressBookState>(
    'emits loading then empty when addresses stream emits empty list',
    setUp: () {
      when(() => watchAddresses(any()))
          .thenAnswer((_) => Stream.value(const Ok([])));
    },
    build: () => AddressBookBloc(
      watchAddresses: watchAddresses,
      saveAddress: saveAddress,
      setDefaultAddress: setDefaultAddress,
      deleteAddress: deleteAddress,
    ),
    act: (bloc) => bloc.add(const AddressBookStarted()),
    expect: () => const [
      AddressBookState(status: AddressBookStatus.loading),
      AddressBookState(status: AddressBookStatus.empty, addresses: []),
    ],
  );

  blocTest<AddressBookBloc, AddressBookState>(
    'emits failure when deleteAddress fails',
    setUp: () {
      when(() => deleteAddress('bad')).thenAnswer(
        (_) async => const Err(NotFoundFailure('Address not found')),
      );
    },
    build: () => AddressBookBloc(
      watchAddresses: watchAddresses,
      saveAddress: saveAddress,
      setDefaultAddress: setDefaultAddress,
      deleteAddress: deleteAddress,
    ),
    act: (bloc) => bloc.add(const AddressDeleted('bad')),
    expect: () => const [
      AddressBookState(
        status: AddressBookStatus.failure,
        failure: NotFoundFailure('Address not found'),
      ),
    ],
  );
}
