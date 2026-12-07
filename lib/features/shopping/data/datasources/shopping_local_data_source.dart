import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/features/shopping/data/models/category_model.dart';
import 'package:basket_run/features/shopping/data/models/product_model.dart';
import 'package:basket_run/features/shopping/data/models/product_variant_model.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class ShoppingLocalDataSource {
  Future<List<CategoryModel>> getCategories();
  Future<List<ProductModel>> getProducts({String? categoryId});
  Future<List<ProductModel>> searchProducts({
    required String query,
    String? categoryId,
    bool inStockOnly = false,
    bool organicOnly = false,
    int? maxPriceCents,
  });
  Future<ProductModel> getProductById(String productId);
  Future<ProductModel> findProductByBarcode(String barcode);
}

final class ShoppingLocalDataSourceImpl implements ShoppingLocalDataSource {
  const ShoppingLocalDataSourceImpl({required this._db});

  final Database _db;

  @override
  Future<List<CategoryModel>> getCategories() async {
    final rows = await _db.query(
      DbTables.categories,
      orderBy: 'sort_order ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  @override
  Future<List<ProductModel>> getProducts({String? categoryId}) async {
    final rows = categoryId == null
        ? await _db.query(DbTables.products, orderBy: 'name ASC')
        : await _db.query(
            DbTables.products,
            where: 'category_id = ?',
            whereArgs: [categoryId],
            orderBy: 'name ASC',
          );
    return _attachVariants(rows);
  }

  @override
  Future<List<ProductModel>> searchProducts({
    required String query,
    String? categoryId,
    bool inStockOnly = false,
    bool organicOnly = false,
    int? maxPriceCents,
  }) async {
    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      whereClauses.add(
        '(LOWER(name) LIKE ? OR LOWER(description) LIKE ? OR barcode = ?)',
      );
      final pattern = '%${trimmed.toLowerCase()}%';
      whereArgs.addAll([pattern, pattern, trimmed]);
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      whereClauses.add('category_id = ?');
      whereArgs.add(categoryId);
    }
    if (inStockOnly) {
      whereClauses.add('stock_qty > 0');
    }
    if (organicOnly) {
      whereClauses.add('is_organic = 1');
    }

    final rows = await _db.query(
      DbTables.products,
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'name ASC',
    );

    final products = await _attachVariants(rows);
    if (maxPriceCents == null) return products;

    return products
        .where((p) => p.variants.any((v) => v.priceCents <= maxPriceCents))
        .toList();
  }

  @override
  Future<ProductModel> getProductById(String productId) async {
    final rows = await _db.query(
      DbTables.products,
      where: 'id = ?',
      whereArgs: [productId],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const NotFoundException('Product not found.');
    }
    final models = await _attachVariants(rows);
    return models.first;
  }

  @override
  Future<ProductModel> findProductByBarcode(String barcode) async {
    final clean = barcode.replaceAll(RegExp(r'\s+'), '');
    if (clean.isEmpty) {
      throw const ValidationException('Enter or scan a valid barcode.');
    }

    final rows = await _db.query(
      DbTables.products,
      where: 'barcode = ?',
      whereArgs: [clean],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw NotFoundException('No product found for barcode "$clean".');
    }
    final models = await _attachVariants(rows);
    return models.first;
  }

  Future<List<ProductModel>> _attachVariants(
    List<Map<String, Object?>> productRows,
  ) async {
    if (productRows.isEmpty) return const [];

    final ids = productRows.map((r) => r['id']! as String).toList();
    final placeholders = List.filled(ids.length, '?').join(', ');
    final variantRows = await _db.query(
      DbTables.productVariants,
      where: 'product_id IN ($placeholders)',
      whereArgs: ids,
      orderBy: 'price_cents ASC',
    );

    final grouped = <String, List<ProductVariantModel>>{};
    for (final row in variantRows) {
      final variant = ProductVariantModel.fromMap(row);
      grouped.putIfAbsent(variant.productId, () => []).add(variant);
    }

    return productRows.map((row) {
      final id = row['id']! as String;
      return ProductModel.fromMap(row, grouped[id] ?? const []);
    }).toList();
  }
}
