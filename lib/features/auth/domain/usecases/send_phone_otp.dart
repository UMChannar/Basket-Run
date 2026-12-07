import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/repositories/auth_repository.dart';

class SendPhoneOtp implements UseCase<void, String> {
  const SendPhoneOtp(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<void>> call(String phoneNumber) =>
      _repository.sendPhoneOtp(phoneNumber);
}
