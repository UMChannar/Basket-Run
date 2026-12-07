import 'package:basket_run/features/auth/domain/entities/app_user.dart';
import 'package:equatable/equatable.dart';

enum AuthStatus { unknown, onboarding, unauthenticated, authenticated }

final class AuthState extends Equatable {
  const AuthState({this.status = AuthStatus.unknown, this.user});

  final AuthStatus status;
  final AppUser? user;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    bool clearUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
    );
  }

  @override
  List<Object?> get props => [status, user];
}
