import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/storage/preferences_service.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/entities/app_user.dart';
import 'package:basket_run/features/auth/domain/usecases/get_current_user.dart';
import 'package:basket_run/features/auth/domain/usecases/sign_in_demo.dart';
import 'package:basket_run/features/auth/domain/usecases/sign_out.dart';
import 'package:basket_run/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this._getCurrentUser,
    required this._signInDemo,
    required this._signOut,
    required this._prefs,
  }) : super(const AuthState());

  final GetCurrentUser _getCurrentUser;
  final SignInDemo _signInDemo;
  final SignOut _signOut;
  final PreferencesService _prefs;

  Future<void> checkSession() async {
    if (!_prefs.isOnboardingSeen) {
      emit(const AuthState(status: AuthStatus.onboarding));
      return;
    }

    final result = await _getCurrentUser(const NoParams());
    switch (result) {
      case Ok(:final value) when value != null:
        emit(AuthState(status: AuthStatus.authenticated, user: value));
      case Ok() || Err():
        emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> completeOnboarding() async {
    await _prefs.setOnboardingSeen(true);
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  void setAuthenticated(AppUser user) {
    emit(AuthState(status: AuthStatus.authenticated, user: user));
  }

  Future<void> enterDemoMode() async {
    await _prefs.setOnboardingSeen(true);
    final result = await _signInDemo(const NoParams());
    if (result case Ok(:final value)) {
      emit(AuthState(status: AuthStatus.authenticated, user: value));
    }
  }

  Future<void> signOut() async {
    await _signOut(const NoParams());
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
