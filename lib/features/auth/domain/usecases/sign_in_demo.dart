import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/entities/app_user.dart';
import 'package:basket_run/features/auth/domain/repositories/auth_repository.dart';

class SignInDemo implements UseCase<AppUser, NoParams> {
  const SignInDemo(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AppUser>> call(NoParams params) => _repository.signInDemo();
}
