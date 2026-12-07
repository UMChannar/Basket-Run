import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/features/auth/domain/entities/app_user.dart';
import 'package:equatable/equatable.dart';

enum LoginStatus { initial, loading, otpSent, authenticated, failure }

final class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.phoneNumber = '',
    this.user,
    this.failure,
  });

  final LoginStatus status;
  final String phoneNumber;
  final AppUser? user;
  final Failure? failure;

  LoginState copyWith({
    LoginStatus? status,
    String? phoneNumber,
    AppUser? user,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      user: user ?? this.user,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, phoneNumber, user, failure];
}
