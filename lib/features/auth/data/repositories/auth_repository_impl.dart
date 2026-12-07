import 'package:basket_run/core/error/guard.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:basket_run/features/auth/domain/entities/app_user.dart';
import 'package:basket_run/features/auth/domain/repositories/auth_repository.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._local);

  final AuthLocalDataSource _local;

  @override
  Future<Result<AppUser?>> getCurrentUser() => guard(() async {
    final model = await _local.getCurrentUser();
    return model?.toEntity();
  });

  @override
  Future<Result<void>> sendPhoneOtp(String phoneNumber) =>
      guard(() => _local.sendPhoneOtp(phoneNumber));

  @override
  Future<Result<AppUser>> verifyPhoneOtp({
    required String phoneNumber,
    required String code,
  }) => guard(() async {
    final model = await _local.verifyPhoneOtp(
      phoneNumber: phoneNumber,
      code: code,
    );
    return model.toEntity();
  });

  @override
  Future<Result<AppUser>> signInDemo() => guard(() async {
    final model = await _local.signInDemo();
    return model.toEntity();
  });

  @override
  Future<Result<AppUser>> updateProfile({
    required String name,
    String? email,
  }) => guard(() async {
    final model = await _local.updateProfile(name: name, email: email);
    return model.toEntity();
  });

  @override
  Future<Result<void>> signOut() => guard(_local.signOut);
}
