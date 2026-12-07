import 'package:basket_run/core/constants/app_constants.dart';
import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/storage/secure_storage_service.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/auth/data/models/app_user_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

abstract interface class AuthLocalDataSource {
  Future<AppUserModel?> getCurrentUser();
  Future<void> sendPhoneOtp(String phoneNumber);
  Future<AppUserModel> verifyPhoneOtp({
    required String phoneNumber,
    required String code,
  });
  Future<AppUserModel> signInDemo();
  Future<AppUserModel> updateProfile({required String name, String? email});
  Future<void> signOut();
}

final class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl({
    required this._db,
    required this._secureStorage,
    required this._clock,
    required this._uuid,
  });

  final Database _db;
  final SecureStorageService _secureStorage;
  final Clock _clock;
  final Uuid _uuid;

  @override
  Future<AppUserModel?> getCurrentUser() async {
    final userId = await _secureStorage.read(SecureStorageKeys.authUserId);
    if (userId == null) return null;

    final rows = await _db.query(
      DbTables.users,
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUserModel.fromMap(rows.first);
  }

  @override
  Future<void> sendPhoneOtp(String phoneNumber) async {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7) {
      throw const ValidationException('Enter a valid phone number.');
    }
    await _secureStorage.write(SecureStorageKeys.authPhone, phoneNumber.trim());
  }

  @override
  Future<AppUserModel> verifyPhoneOtp({
    required String phoneNumber,
    required String code,
  }) async {
    final trimmedCode = code.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(trimmedCode)) {
      throw const AuthException('Enter a valid 6-digit verification code.');
    }

    // MVP Demo: accept 123456 or any 6-digit code for frictionless single-device demo.
    final nowMs = _clock.nowUtc().millisecondsSinceEpoch;
    final cleanPhone = phoneNumber.trim();

    final existing = await _db.query(
      DbTables.users,
      where: 'id = ?',
      whereArgs: [AppConstants.demoUserId],
      limit: 1,
    );

    late final AppUserModel user;
    if (existing.isNotEmpty) {
      final current = AppUserModel.fromMap(existing.first);
      user = AppUserModel(
        id: current.id,
        name: current.name,
        phone: cleanPhone,
        email: current.email,
        createdAtMs: current.createdAtMs,
        updatedAtMs: nowMs,
      );
      await _db.update(
        DbTables.users,
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
    } else {
      user = AppUserModel(
        id: AppConstants.demoUserId,
        name: 'Basket Runner',
        phone: cleanPhone,
        createdAtMs: nowMs,
        updatedAtMs: nowMs,
      );
      await _db.insert(DbTables.users, user.toMap());
    }

    await _secureStorage.write(SecureStorageKeys.authUserId, user.id);
    await _secureStorage.write(SecureStorageKeys.authToken, _uuid.v4());
    await _secureStorage.write(SecureStorageKeys.authPhone, user.phone);
    return user;
  }

  @override
  Future<AppUserModel> signInDemo() async {
    final rows = await _db.query(
      DbTables.users,
      where: 'id = ?',
      whereArgs: [AppConstants.demoUserId],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const CacheException('Demo profile not found in local database.');
    }
    final user = AppUserModel.fromMap(rows.first);
    await _secureStorage.write(SecureStorageKeys.authUserId, user.id);
    await _secureStorage.write(
      SecureStorageKeys.authToken,
      'demo_${_uuid.v4()}',
    );
    await _secureStorage.write(SecureStorageKeys.authPhone, user.phone);
    return user;
  }

  @override
  Future<AppUserModel> updateProfile({
    required String name,
    String? email,
  }) async {
    final current = await getCurrentUser();
    if (current == null) {
      throw const AuthException('Please sign in first.');
    }
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationException('Name cannot be empty.');
    }
    final updated = AppUserModel(
      id: current.id,
      name: trimmedName,
      phone: current.phone,
      email: email?.trim().isEmpty ?? true ? null : email!.trim(),
      createdAtMs: current.createdAtMs,
      updatedAtMs: _clock.nowUtc().millisecondsSinceEpoch,
    );
    await _db.update(
      DbTables.users,
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [updated.id],
    );
    return updated;
  }

  @override
  Future<void> signOut() async {
    await _secureStorage.delete(SecureStorageKeys.authToken);
    await _secureStorage.delete(SecureStorageKeys.authUserId);
    await _secureStorage.delete(SecureStorageKeys.authPhone);
  }
}
