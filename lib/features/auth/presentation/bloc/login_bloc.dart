import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/usecases/send_phone_otp.dart';
import 'package:basket_run/features/auth/domain/usecases/sign_in_demo.dart';
import 'package:basket_run/features/auth/domain/usecases/verify_phone_otp.dart';
import 'package:basket_run/features/auth/presentation/bloc/login_event.dart';
import 'package:basket_run/features/auth/presentation/bloc/login_state.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({
    required this._sendPhoneOtp,
    required this._verifyPhoneOtp,
    required this._signInDemo,
  }) : super(const LoginState()) {
    on<PhoneOtpRequested>(_onPhoneOtpRequested, transformer: droppable());
    on<OtpSubmitted>(_onOtpSubmitted, transformer: droppable());
    on<DemoSignInRequested>(_onDemoSignInRequested, transformer: droppable());
  }

  final SendPhoneOtp _sendPhoneOtp;
  final VerifyPhoneOtp _verifyPhoneOtp;
  final SignInDemo _signInDemo;

  Future<void> _onPhoneOtpRequested(
    PhoneOtpRequested event,
    Emitter<LoginState> emit,
  ) async {
    emit(
      state.copyWith(
        status: LoginStatus.loading,
        phoneNumber: event.phoneNumber,
        clearFailure: true,
      ),
    );

    final result = await _sendPhoneOtp(event.phoneNumber);
    switch (result) {
      case Ok():
        emit(
          state.copyWith(
            status: LoginStatus.otpSent,
            phoneNumber: event.phoneNumber,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(status: LoginStatus.failure, failure: failure));
    }
  }

  Future<void> _onOtpSubmitted(
    OtpSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(state.copyWith(status: LoginStatus.loading, clearFailure: true));

    final result = await _verifyPhoneOtp(
      VerifyOtpParams(phoneNumber: event.phoneNumber, code: event.code),
    );
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: LoginStatus.authenticated, user: value));
      case Err(:final failure):
        emit(state.copyWith(status: LoginStatus.failure, failure: failure));
    }
  }

  Future<void> _onDemoSignInRequested(
    DemoSignInRequested event,
    Emitter<LoginState> emit,
  ) async {
    emit(state.copyWith(status: LoginStatus.loading, clearFailure: true));

    final result = await _signInDemo(const NoParams());
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: LoginStatus.authenticated, user: value));
      case Err(:final failure):
        emit(state.copyWith(status: LoginStatus.failure, failure: failure));
    }
  }
}
