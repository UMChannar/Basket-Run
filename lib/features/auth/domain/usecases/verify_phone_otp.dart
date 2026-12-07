import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/entities/app_user.dart';
import 'package:basket_run/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';

final class VerifyOtpParams extends Equatable {
  const VerifyOtpParams({required this.phoneNumber, required this.code});

  final String phoneNumber;
  final String code;

  @override
  List<Object?> get props => [phoneNumber, code];
}

class VerifyPhoneOtp implements UseCase<AppUser, VerifyOtpParams> {
  const VerifyPhoneOtp(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AppUser>> call(VerifyOtpParams params) => _repository
      .verifyPhoneOtp(phoneNumber: params.phoneNumber, code: params.code);
}
