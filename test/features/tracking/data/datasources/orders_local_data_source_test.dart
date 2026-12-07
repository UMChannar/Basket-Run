import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/database/app_database.dart';
import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/tracking/data/datasources/orders_local_data_source.dart';
import 'package:basket_run/features/tracking/domain/entities/order.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late DbChangeNotifier notifier;
  late OrdersLocalDataSourceImpl dataSource;

  setUp(() async {
    db = await AppDatabase.open(
      clock: const SystemClock(),
      customPath: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    notifier = DbChangeNotifier();
    dataSource = OrdersLocalDataSourceImpl(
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

  test(
    'advanceOrderStatus progresses packing -> outForDelivery -> delivered',
    () async {
      await dataSource.advanceOrderStatus('ord_active_1048');
      var active = await dataSource.getLatestActiveOrder();
      expect(OrderStatus.fromDb(active!.status), OrderStatus.outForDelivery);

      await dataSource.advanceOrderStatus('ord_active_1048');
      active = await dataSource.getLatestActiveOrder();
      expect(active, isNull);
    },
  );

  test('reorderPastOrder copies past order items into local cart', () async {
    final count = await dataSource.reorderPastOrder('ord_past_1042');
    expect(count, 3);

    final cartRows = await db.query(DbTables.cartItems);
    expect(cartRows, hasLength(3));
  });
}
