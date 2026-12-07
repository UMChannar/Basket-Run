import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/database/app_database.dart';
import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/checkout/data/datasources/cart_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late DbChangeNotifier notifier;
  late CartLocalDataSourceImpl dataSource;

  setUp(() async {
    db = await AppDatabase.open(
      clock: const SystemClock(),
      customPath: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    notifier = DbChangeNotifier();
    dataSource = CartLocalDataSourceImpl(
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

  test('addToCart merges same product+variant and updates quantity', () async {
    await dataSource.addToCart(
      productId: 'prod_avocado',
      variantId: 'var_avo_500',
      quantity: 2,
    );
    await dataSource.addToCart(
      productId: 'prod_avocado',
      variantId: 'var_avo_500',
      quantity: 1,
    );

    final items = await dataSource.getCartItems();
    expect(items, hasLength(1));
    expect(items.first.quantity, 3);
    expect(items.first.unitPriceCents, 450);
  });

  test(
    'placeOrder enforces min order, creates order+items, and clears cart',
    () async {
      await dataSource.addToCart(
        productId: 'prod_avocado',
        variantId: 'var_avo_500',
        quantity: 1, // $4.50 < $15.00
      );

      expect(
        () => dataSource.placeOrder(
          addressSnapshot: 'Home',
          slotDate: 'Today',
          slotWindow: '4:00 – 6:00 PM',
          paymentMethod: 'Apple Pay',
          deliveryFeeCents: 0,
        ),
        throwsA(isA<ValidationException>()),
      );

      // Add more to exceed $15.00
      await dataSource.addToCart(
        productId: 'prod_avocado',
        variantId: 'var_avo_500',
        quantity: 3, // total 4 * $4.50 = $18.00
      );

      final orderId = await dataSource.placeOrder(
        addressSnapshot: 'Home',
        slotDate: 'Today',
        slotWindow: '4:00 – 6:00 PM',
        paymentMethod: 'Apple Pay',
        deliveryFeeCents: 299,
      );

      expect(orderId, isNotEmpty);
      expect(await dataSource.getCartItems(), isEmpty);

      final orderRows = await db.query(
        DbTables.orders,
        where: 'id = ?',
        whereArgs: [orderId],
      );
      expect(orderRows, hasLength(1));
      expect(orderRows.first['total_cents'], 2099);
    },
  );
}
