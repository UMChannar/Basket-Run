import 'package:basket_run/core/constants/app_constants.dart';
import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/checkout/data/models/cart_item_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

abstract interface class CartLocalDataSource {
  Stream<List<CartItemModel>> watchCart();
  Future<List<CartItemModel>> getCartItems();
  Future<void> addToCart({
    required String productId,
    required String variantId,
    required int quantity,
    String substitutionPref = 'similar_brand',
  });
  Future<void> updateQuantity({
    required String cartItemId,
    required int quantity,
  });
  Future<void> updateSubstitutionPref({
    required String cartItemId,
    required String substitutionPref,
  });
  Future<void> removeItem(String cartItemId);
  Future<void> clearCart();
  Future<String> placeOrder({
    required String addressSnapshot,
    required String slotDate,
    required String slotWindow,
    required String paymentMethod,
    required int deliveryFeeCents,
  });
}

final class CartLocalDataSourceImpl implements CartLocalDataSource {
  const CartLocalDataSourceImpl({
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
  Stream<List<CartItemModel>> watchCart() async* {
    yield await getCartItems();
    await for (final _ in _changeNotifier.watchTable(DbTables.cartItems)) {
      yield await getCartItems();
    }
  }

  @override
  Future<List<CartItemModel>> getCartItems() async {
    final rows = await _db.rawQuery('''
      SELECT
        c.id,
        c.product_id,
        c.variant_id,
        c.quantity,
        c.substitution_pref,
        p.name AS product_name,
        p.icon,
        p.stock_qty,
        v.label AS variant_label,
        v.price_cents
      FROM ${DbTables.cartItems} c
      INNER JOIN ${DbTables.products} p ON p.id = c.product_id
      INNER JOIN ${DbTables.productVariants} v ON v.id = c.variant_id
      ORDER BY c.updated_at DESC
    ''');
    return rows.map(CartItemModel.fromJoinedMap).toList();
  }

  @override
  Future<void> addToCart({
    required String productId,
    required String variantId,
    required int quantity,
    String substitutionPref = 'similar_brand',
  }) async {
    if (quantity <= 0) {
      throw const ValidationException('Quantity must be at least 1.');
    }

    final nowMs = _clock.nowUtc().millisecondsSinceEpoch;
    final existing = await _db.query(
      DbTables.cartItems,
      where: 'product_id = ? AND variant_id = ?',
      whereArgs: [productId, variantId],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      final currentQty = existing.first['quantity']! as int;
      await _db.update(
        DbTables.cartItems,
        {
          'quantity': currentQty + quantity,
          'substitution_pref': substitutionPref,
          'updated_at': nowMs,
        },
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    } else {
      await _db.insert(DbTables.cartItems, {
        'id': _uuid.v4(),
        'product_id': productId,
        'variant_id': variantId,
        'quantity': quantity,
        'substitution_pref': substitutionPref,
        'updated_at': nowMs,
      });
    }

    _changeNotifier.notifyTableChanged(DbTables.cartItems);
  }

  @override
  Future<void> updateQuantity({
    required String cartItemId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      await removeItem(cartItemId);
      return;
    }

    final updated = await _db.update(
      DbTables.cartItems,
      {
        'quantity': quantity,
        'updated_at': _clock.nowUtc().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [cartItemId],
    );
    if (updated == 0) {
      throw const NotFoundException('Basket item not found.');
    }
    _changeNotifier.notifyTableChanged(DbTables.cartItems);
  }

  @override
  Future<void> updateSubstitutionPref({
    required String cartItemId,
    required String substitutionPref,
  }) async {
    final updated = await _db.update(
      DbTables.cartItems,
      {
        'substitution_pref': substitutionPref,
        'updated_at': _clock.nowUtc().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [cartItemId],
    );
    if (updated == 0) {
      throw const NotFoundException('Basket item not found.');
    }
    _changeNotifier.notifyTableChanged(DbTables.cartItems);
  }

  @override
  Future<void> removeItem(String cartItemId) async {
    await _db.delete(
      DbTables.cartItems,
      where: 'id = ?',
      whereArgs: [cartItemId],
    );
    _changeNotifier.notifyTableChanged(DbTables.cartItems);
  }

  @override
  Future<void> clearCart() async {
    await _db.delete(DbTables.cartItems);
    _changeNotifier.notifyTableChanged(DbTables.cartItems);
  }

  @override
  Future<String> placeOrder({
    required String addressSnapshot,
    required String slotDate,
    required String slotWindow,
    required String paymentMethod,
    required int deliveryFeeCents,
  }) async {
    final items = await getCartItems();
    if (items.isEmpty) {
      throw const ValidationException('Your basket is empty.');
    }

    final subtotalCents = items.fold<int>(
      0,
      (sum, item) => sum + (item.unitPriceCents * item.quantity),
    );
    if (subtotalCents < AppConstants.minOrderCents) {
      throw const ValidationException(
        'Minimum order is \$15.00 before delivery.',
      );
    }

    final effectiveFee =
        subtotalCents >= AppConstants.freeDeliveryThresholdCents
        ? 0
        : deliveryFeeCents;
    final totalCents = subtotalCents + effectiveFee;
    final nowMs = _clock.nowUtc().millisecondsSinceEpoch;
    final orderId = _uuid.v4();
    final shortCode = (nowMs % 9000 + 1000).toString();
    final orderNumber = 'BR-$shortCode';

    await _db.transaction((txn) async {
      await txn.insert(DbTables.orders, {
        'id': orderId,
        'order_number': orderNumber,
        'status': 'placed',
        'address_snapshot': addressSnapshot,
        'slot_date': slotDate,
        'slot_window': slotWindow,
        'payment_method': paymentMethod,
        'subtotal_cents': subtotalCents,
        'delivery_fee_cents': effectiveFee,
        'total_cents': totalCents,
        'shopper_note': 'Order received. Assigning a personal shopper shortly.',
        'created_at': nowMs,
        'updated_at': nowMs,
      });

      for (final item in items) {
        await txn.insert(DbTables.orderItems, {
          'id': _uuid.v4(),
          'order_id': orderId,
          'product_id': item.productId,
          'variant_id': item.variantId,
          'product_name': item.productName,
          'variant_label': item.variantLabel,
          'icon': item.icon,
          'unit_price_cents': item.unitPriceCents,
          'quantity': item.quantity,
          'substitution_pref': item.substitutionPref,
        });
      }

      await txn.delete(DbTables.cartItems);
    });

    _changeNotifier
      ..notifyTableChanged(DbTables.cartItems)
      ..notifyTableChanged(DbTables.orders);

    return orderId;
  }
}
