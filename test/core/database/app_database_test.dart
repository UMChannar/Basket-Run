import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/database/app_database.dart';
import 'package:basket_run/core/database/seed_data.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final class _FixedClock implements Clock {
  const _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;

  @override
  DateTime nowUtc() => _now.toUtc();
}

void main() {
  sqfliteFfiInit();

  late Database db;
  final fixedClock = _FixedClock(DateTime.utc(2026, 12, 7, 14, 0));

  setUp(() async {
    db = await AppDatabase.open(
      clock: fixedClock,
      customPath: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'enables foreign keys and creates all 12 tables with seed data',
    () async {
      final fk = await db.rawQuery('PRAGMA foreign_keys');
      expect(fk.first.values.first, 1);

      final users = await db.query(DbTables.users);
      final addresses = await db.query(DbTables.addresses);
      final categories = await db.query(DbTables.categories);
      final products = await db.query(DbTables.products);
      final variants = await db.query(DbTables.productVariants);
      final lists = await db.query(DbTables.shoppingLists);
      final listItems = await db.query(DbTables.shoppingListItems);
      final orders = await db.query(DbTables.orders);
      final orderItems = await db.query(DbTables.orderItems);
      final supportMessages = await db.query(DbTables.supportMessages);

      expect(users, hasLength(1));
      expect(addresses, hasLength(2));
      expect(categories, hasLength(8));
      expect(products.length, greaterThanOrEqualTo(12));
      expect(variants.length, greaterThanOrEqualTo(18));
      expect(lists, hasLength(2));
      expect(listItems, hasLength(6));
      expect(orders, hasLength(2));
      expect(orderItems, hasLength(6));
      expect(supportMessages, hasLength(1));
    },
  );

  test('seedInitialData is idempotent when called twice', () async {
    final beforeCount = (await db.query(DbTables.products)).length;
    await seedInitialData(db, fixedClock.nowUtc().millisecondsSinceEpoch);
    final afterCount = (await db.query(DbTables.products)).length;

    expect(afterCount, beforeCount);
  });
}
