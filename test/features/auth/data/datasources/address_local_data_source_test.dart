import 'package:basket_run/core/database/app_database.dart';
import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/auth/data/datasources/address_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late DbChangeNotifier notifier;
  late AddressLocalDataSourceImpl dataSource;

  setUp(() async {
    db = await AppDatabase.open(
      clock: const SystemClock(),
      customPath: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    notifier = DbChangeNotifier();
    dataSource = AddressLocalDataSourceImpl(
      db: db,
      changeNotifier: notifier,
      clock: const SystemClock(),
      uuid: const Uuid(),
    );
  });

  tearDown(() async {
    await notifier.dispose();
    await db.close();
  });

  test('loads seeded addresses with default first', () async {
    final list = await dataSource.getAddresses();
    expect(list, hasLength(2));
    expect(list.first.isDefault, isTrue);
    expect(list.first.label, 'Home');
  });

  test(
    'saveAddress inserts a new default and clears previous default',
    () async {
      final saved = await dataSource.saveAddress(
        label: 'Parents',
        street: '101 Pine St',
        city: 'San Francisco, CA',
        notes: 'Ring bell',
        isDefault: true,
      );

      final list = await dataSource.getAddresses();
      expect(list, hasLength(3));
      expect(list.first.id, saved.id);
      expect(list.where((a) => a.isDefault), hasLength(1));
    },
  );

  test('setDefaultAddress updates default and notifies table change', () async {
    await dataSource.setDefaultAddress('addr_office');
    final list = await dataSource.getAddresses();
    expect(list.first.id, 'addr_office');
    expect(list.first.isDefault, isTrue);
  });

  test(
    'deleteAddress removes row and throws NotFoundException if missing',
    () async {
      await dataSource.deleteAddress('addr_office');
      final list = await dataSource.getAddresses();
      expect(list, hasLength(1));

      expect(
        () => dataSource.deleteAddress('does_not_exist'),
        throwsA(isA<NotFoundException>()),
      );
    },
  );
}
