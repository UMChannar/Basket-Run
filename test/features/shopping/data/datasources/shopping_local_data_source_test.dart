import 'package:basket_run/core/database/app_database.dart';
import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/shopping/data/datasources/shopping_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late ShoppingLocalDataSourceImpl dataSource;

  setUp(() async {
    db = await AppDatabase.open(
      clock: const SystemClock(),
      customPath: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    dataSource = ShoppingLocalDataSourceImpl(db: db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'getCategories returns 8 seeded categories ordered by sort_order',
    () async {
      final cats = await dataSource.getCategories();
      expect(cats, hasLength(8));
      expect(cats.first.name, 'Fruits');
    },
  );

  test('getProducts attaches variants to every product', () async {
    final products = await dataSource.getProducts();
    expect(products.length, greaterThanOrEqualTo(12));
    for (final p in products) {
      expect(p.variants, isNotEmpty);
    }
  });

  test(
    'searchProducts filters by query, inStockOnly, and organicOnly',
    () async {
      final organicInStock = await dataSource.searchProducts(
        query: 'organic',
        inStockOnly: true,
        organicOnly: true,
      );
      expect(organicInStock, isNotEmpty);
      expect(
        organicInStock.every((p) => p.stockQty > 0 && p.isOrganic),
        isTrue,
      );
    },
  );

  test(
    'findProductByBarcode resolves known barcode and throws on unknown',
    () async {
      final milk = await dataSource.findProductByBarcode('049000028904');
      expect(milk.id, 'prod_milk');

      expect(
        () => dataSource.findProductByBarcode('999999999999'),
        throwsA(isA<NotFoundException>()),
      );
    },
  );
}
