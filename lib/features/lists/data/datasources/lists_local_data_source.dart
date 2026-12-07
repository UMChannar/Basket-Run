import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/lists/data/models/shopping_list_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

abstract interface class ListsLocalDataSource {
  Stream<List<ShoppingListModel>> watchLists();
  Future<List<ShoppingListModel>> getLists();
  Future<ShoppingListModel> createList({
    required String name,
    required String icon,
  });
  Future<void> deleteList(String listId);
  Future<void> updateItemSubstitution({
    required String itemId,
    required String substitutionPref,
  });
  Future<int> addListToCart(String listId);
}

final class ListsLocalDataSourceImpl implements ListsLocalDataSource {
  const ListsLocalDataSourceImpl({
    required this._db,
    required this._changeNotifier,
    required this._clock,
    required this._uuid,
  });

  final Database _db;
  final DbChangeNotifier _changeNotifier;
  final Clock _clock;
  final Uuid _uuid;

  @override
  Stream<List<ShoppingListModel>> watchLists() async* {
    yield await getLists();
    await for (final table in _changeNotifier.changes) {
      if (table == DbTables.shoppingLists ||
          table == DbTables.shoppingListItems) {
        yield await getLists();
      }
    }
  }

  @override
  Future<List<ShoppingListModel>> getLists() async {
    final listRows = await _db.query(
      DbTables.shoppingLists,
      orderBy: 'updated_at DESC',
    );
    if (listRows.isEmpty) return const [];

    final itemRows = await _db.rawQuery('''
      SELECT
        li.id,
        li.list_id,
        li.product_id,
        li.variant_id,
        li.quantity,
        li.substitution_pref,
        p.name AS product_name,
        p.icon,
        v.label AS variant_label,
        v.price_cents
      FROM ${DbTables.shoppingListItems} li
      INNER JOIN ${DbTables.products} p ON p.id = li.product_id
      INNER JOIN ${DbTables.productVariants} v ON v.id = li.variant_id
    ''');

    final grouped = <String, List<ShoppingListItemModel>>{};
    for (final row in itemRows) {
      final item = ShoppingListItemModel.fromJoinedMap(row);
      grouped.putIfAbsent(item.listId, () => []).add(item);
    }

    return listRows.map((row) {
      final id = row['id']! as String;
      return ShoppingListModel.fromMap(row, grouped[id] ?? const []);
    }).toList();
  }

  @override
  Future<ShoppingListModel> createList({
    required String name,
    required String icon,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw const ValidationException('List name cannot be empty.');
    }
    final nowMs = _clock.nowUtc().millisecondsSinceEpoch;
    final id = _uuid.v4();
    await _db.insert(DbTables.shoppingLists, {
      'id': id,
      'name': cleanName,
      'icon': icon,
      'created_at': nowMs,
      'updated_at': nowMs,
    });
    _changeNotifier.notifyTableChanged(DbTables.shoppingLists);
    return ShoppingListModel(
      id: id,
      name: cleanName,
      icon: icon,
      items: const [],
      createdAtMs: nowMs,
      updatedAtMs: nowMs,
    );
  }

  @override
  Future<void> deleteList(String listId) async {
    await _db.delete(
      DbTables.shoppingLists,
      where: 'id = ?',
      whereArgs: [listId],
    );
    _changeNotifier.notifyTableChanged(DbTables.shoppingLists);
  }

  @override
  Future<void> updateItemSubstitution({
    required String itemId,
    required String substitutionPref,
  }) async {
    final updated = await _db.update(
      DbTables.shoppingListItems,
      {'substitution_pref': substitutionPref},
      where: 'id = ?',
      whereArgs: [itemId],
    );
    if (updated == 0) {
      throw const NotFoundException('List item not found.');
    }
    _changeNotifier.notifyTableChanged(DbTables.shoppingListItems);
  }

  @override
  Future<int> addListToCart(String listId) async {
    final items = await _db.query(
      DbTables.shoppingListItems,
      where: 'list_id = ?',
      whereArgs: [listId],
    );
    if (items.isEmpty) return 0;

    final nowMs = _clock.nowUtc().millisecondsSinceEpoch;
    await _db.transaction((txn) async {
      for (final item in items) {
        final productId = item['product_id']! as String;
        final variantId = item['variant_id']! as String;
        final qty = item['quantity']! as int;
        final sub = item['substitution_pref']! as String;

        final existing = await txn.query(
          DbTables.cartItems,
          where: 'product_id = ? AND variant_id = ?',
          whereArgs: [productId, variantId],
          limit: 1,
        );
        if (existing.isNotEmpty) {
          final currentQty = existing.first['quantity']! as int;
          await txn.update(
            DbTables.cartItems,
            {
              'quantity': currentQty + qty,
              'substitution_pref': sub,
              'updated_at': nowMs,
            },
            where: 'id = ?',
            whereArgs: [existing.first['id']],
          );
        } else {
          await txn.insert(DbTables.cartItems, {
            'id': _uuid.v4(),
            'product_id': productId,
            'variant_id': variantId,
            'quantity': qty,
            'substitution_pref': sub,
            'updated_at': nowMs,
          });
        }
      }
    });

    _changeNotifier.notifyTableChanged(DbTables.cartItems);
    return items.length;
  }
}
