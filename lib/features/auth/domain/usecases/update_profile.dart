import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/entities/app_user.dart';
import 'package:basket_run/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';

final class UpdateProfileParams extends Equatable {
  const UpdateProfileParams({required this.name, this.email});

  final String name;
  final String? email;

  @override
  List<Object?> get props => [name, email];
}

class UpdateProfile implements UseCase<AppUser, UpdateProfileParams> {
  const UpdateProfile(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AppUser>> call(UpdateProfileParams params) =>
      _repository.updateProfile(name: params.name, email: params.email);
}
