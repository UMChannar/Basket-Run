import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/database/app_database.dart';
import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/lists/data/datasources/lists_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late DbChangeNotifier notifier;
  late ListsLocalDataSourceImpl dataSource;

  setUp(() async {
    db = await AppDatabase.open(
      clock: const SystemClock(),
      customPath: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    notifier = DbChangeNotifier();
    dataSource = ListsLocalDataSourceImpl(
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

  test('loads seeded shopping lists and supports create/delete', () async {
    final seeded = await dataSource.getLists();
    expect(seeded, hasLength(2));

    final created = await dataSource.createList(
      name: 'Smoothie Pack',
      icon: '🍓',
    );
    expect((await dataSource.getLists()), hasLength(3));

    await dataSource.deleteList(created.id);
    expect((await dataSource.getLists()), hasLength(2));
  });

  test(
    'updateItemSubstitution persists new rule and addListToCart copies items',
    () async {
      await dataSource.updateItemSubstitution(
        itemId: 'li_1',
        substitutionPref: 'call_me',
      );

      final addedCount = await dataSource.addListToCart('list_weekly');
      expect(addedCount, 4);

      final cartRows = await db.query(DbTables.cartItems);
      expect(cartRows, hasLength(4));
    },
  );
}
