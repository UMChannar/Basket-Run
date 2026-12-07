import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/entities/app_user.dart';
import 'package:basket_run/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUser implements UseCase<AppUser?, NoParams> {
  const GetCurrentUser(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AppUser?>> call(NoParams params) =>
      _repository.getCurrentUser();
}
