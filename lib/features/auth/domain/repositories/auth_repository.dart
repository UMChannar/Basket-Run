import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/auth/domain/entities/app_user.dart';

abstract interface class AuthRepository {
  Future<Result<AppUser?>> getCurrentUser();
  Future<Result<void>> sendPhoneOtp(String phoneNumber);
  Future<Result<AppUser>> verifyPhoneOtp({
    required String phoneNumber,
    required String code,
  });
  Future<Result<AppUser>> signInDemo();
  Future<Result<AppUser>> updateProfile({required String name, String? email});
  Future<Result<void>> signOut();
}
