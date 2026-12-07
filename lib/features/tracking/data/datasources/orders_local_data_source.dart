import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/tracking/data/models/order_model.dart';
import 'package:basket_run/features/tracking/domain/entities/order.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

abstract interface class OrdersLocalDataSource {
  Stream<List<OrderModel>> watchOrders();
  Future<List<OrderModel>> getOrders();
  Future<OrderModel?> getLatestActiveOrder();
  Future<void> advanceOrderStatus(String orderId);
  Future<int> reorderPastOrder(String orderId);
}

final class OrdersLocalDataSourceImpl implements OrdersLocalDataSource {
  const OrdersLocalDataSourceImpl({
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
  Stream<List<OrderModel>> watchOrders() async* {
    yield await getOrders();
    await for (final _ in _changeNotifier.watchTable(DbTables.orders)) {
      yield await getOrders();
    }
  }

  @override
  Future<List<OrderModel>> getOrders() async {
    final orderRows = await _db.query(
      DbTables.orders,
      orderBy: 'created_at DESC',
    );
    if (orderRows.isEmpty) return const [];

    final itemRows = await _db.query(DbTables.orderItems);
    final grouped = <String, List<OrderItemModel>>{};
    for (final row in itemRows) {
      final item = OrderItemModel.fromMap(row);
      grouped.putIfAbsent(item.orderId, () => []).add(item);
    }

    return orderRows.map((row) {
      final id = row['id']! as String;
      return OrderModel.fromMap(row, grouped[id] ?? const []);
    }).toList();
  }

  @override
  Future<OrderModel?> getLatestActiveOrder() async {
    final orders = await getOrders();
    for (final o in orders) {
      if (OrderStatus.fromDb(o.status).isActive) {
        return o;
      }
    }
    return null;
  }

  @override
  Future<void> advanceOrderStatus(String orderId) async {
    final rows = await _db.query(
      DbTables.orders,
      where: 'id = ?',
      whereArgs: [orderId],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const NotFoundException('Order not found.');
    }

    final current = OrderStatus.fromDb(rows.first['status']! as String);
    final next = current.next;
    if (next == null) return;

    final note = switch (next) {
      OrderStatus.confirmed =>
        'Store confirmed your items and assigned shopper Alex.',
      OrderStatus.packing =>
        'Shopper Alex is packing fresh produce per your substitution rules.',
      OrderStatus.outForDelivery =>
        'Alex is on the way! Arriving within your scheduled slot.',
      OrderStatus.delivered => 'Delivered safely to your doorstep.',
      OrderStatus.placed => 'Order received.',
    };

    await _db.update(
      DbTables.orders,
      {
        'status': next.dbValue,
        'shopper_note': note,
        'updated_at': _clock.nowUtc().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [orderId],
    );

    _changeNotifier.notifyTableChanged(DbTables.orders);
  }

  @override
  Future<int> reorderPastOrder(String orderId) async {
    final items = await _db.query(
      DbTables.orderItems,
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    if (items.isEmpty) {
      throw const NotFoundException('No items found in this order.');
    }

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
