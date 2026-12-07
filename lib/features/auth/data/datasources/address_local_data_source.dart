import 'dart:async';

import 'package:basket_run/core/constants/app_constants.dart';
import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/auth/data/models/delivery_address_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

abstract interface class AddressLocalDataSource {
  Stream<List<DeliveryAddressModel>> watchAddresses();
  Future<List<DeliveryAddressModel>> getAddresses();
  Future<DeliveryAddressModel> saveAddress({
    String? id,
    required String label,
    required String street,
    required String city,
    String? notes,
    required bool isDefault,
  });
  Future<void> setDefaultAddress(String addressId);
  Future<void> deleteAddress(String addressId);
}

final class AddressLocalDataSourceImpl implements AddressLocalDataSource {
  const AddressLocalDataSourceImpl({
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
  Stream<List<DeliveryAddressModel>> watchAddresses() async* {
    yield await getAddresses();
    await for (final _ in _changeNotifier.watchTable(DbTables.addresses)) {
      yield await getAddresses();
    }
  }

  @override
  Future<List<DeliveryAddressModel>> getAddresses() async {
    final rows = await _db.query(
      DbTables.addresses,
      orderBy: 'is_default DESC, created_at DESC',
    );
    return rows.map(DeliveryAddressModel.fromMap).toList();
  }

  @override
  Future<DeliveryAddressModel> saveAddress({
    String? id,
    required String label,
    required String street,
    required String city,
    String? notes,
    required bool isDefault,
  }) async {
    final cleanLabel = label.trim();
    final cleanStreet = street.trim();
    final cleanCity = city.trim();
    if (cleanLabel.isEmpty || cleanStreet.isEmpty || cleanCity.isEmpty) {
      throw const ValidationException('Label, street, and city are required.');
    }

    final addressId = id ?? _uuid.v4();
    final nowMs = _clock.nowUtc().millisecondsSinceEpoch;
    final model = DeliveryAddressModel(
      id: addressId,
      userId: AppConstants.demoUserId,
      label: cleanLabel,
      street: cleanStreet,
      city: cleanCity,
      notes: notes?.trim().isEmpty ?? true ? null : notes!.trim(),
      isDefault: isDefault,
      createdAtMs: nowMs,
    );

    await _db.transaction((txn) async {
      if (isDefault) {
        await txn.update(DbTables.addresses, {'is_default': 0});
      }
      if (id != null) {
        await txn.update(
          DbTables.addresses,
          model.toMap(),
          where: 'id = ?',
          whereArgs: [id],
        );
      } else {
        await txn.insert(
          DbTables.addresses,
          model.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });

    _changeNotifier.notifyTableChanged(DbTables.addresses);
    return model;
  }

  @override
  Future<void> setDefaultAddress(String addressId) async {
    await _db.transaction((txn) async {
      await txn.update(DbTables.addresses, {'is_default': 0});
      final updated = await txn.update(
        DbTables.addresses,
        {'is_default': 1},
        where: 'id = ?',
        whereArgs: [addressId],
      );
      if (updated == 0) {
        throw const NotFoundException('Address not found.');
      }
    });
    _changeNotifier.notifyTableChanged(DbTables.addresses);
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    final deleted = await _db.delete(
      DbTables.addresses,
      where: 'id = ?',
      whereArgs: [addressId],
    );
    if (deleted == 0) {
      throw const NotFoundException('Address not found.');
    }
    _changeNotifier.notifyTableChanged(DbTables.addresses);
  }
}
