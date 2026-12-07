import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/auth/domain/entities/app_user.dart';
import 'package:basket_run/features/auth/domain/usecases/send_phone_otp.dart';
import 'package:basket_run/features/auth/domain/usecases/sign_in_demo.dart';
import 'package:basket_run/features/auth/domain/usecases/verify_phone_otp.dart';
import 'package:basket_run/features/auth/presentation/bloc/login_bloc.dart';
import 'package:basket_run/features/auth/presentation/bloc/login_event.dart';
import 'package:basket_run/features/auth/presentation/bloc/login_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSendPhoneOtp extends Mock implements SendPhoneOtp {}

class _MockVerifyPhoneOtp extends Mock implements VerifyPhoneOtp {}

class _MockSignInDemo extends Mock implements SignInDemo {}

void main() {
  late _MockSendPhoneOtp sendOtp;
  late _MockVerifyPhoneOtp verifyOtp;
  late _MockSignInDemo signInDemo;

  final user = AppUser(
    id: 'user_1',
    name: 'Usama',
    phone: '+14158904421',
    createdAt: DateTime.utc(2026, 12, 1),
    updatedAt: DateTime.utc(2026, 12, 1),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const VerifyOtpParams(phoneNumber: '+14158904421', code: '123456'),
    );
  });

  setUp(() {
    sendOtp = _MockSendPhoneOtp();
    verifyOtp = _MockVerifyPhoneOtp();
    signInDemo = _MockSignInDemo();
  });

  blocTest<LoginBloc, LoginState>(
    'emits loading then otpSent on valid PhoneOtpRequested',
    setUp: () {
      when(() => sendOtp(any())).thenAnswer((_) async => const Ok(null));
    },
    build: () => LoginBloc(
      sendPhoneOtp: sendOtp,
      verifyPhoneOtp: verifyOtp,
      signInDemo: signInDemo,
    ),
    act: (bloc) => bloc.add(const PhoneOtpRequested('+14158904421')),
    expect: () => const [
      LoginState(status: LoginStatus.loading, phoneNumber: '+14158904421'),
      LoginState(status: LoginStatus.otpSent, phoneNumber: '+14158904421'),
    ],
  );

  blocTest<LoginBloc, LoginState>(
    'emits loading then authenticated on OtpSubmitted success',
    setUp: () {
      when(() => verifyOtp(any())).thenAnswer((_) async => Ok(user));
    },
    build: () => LoginBloc(
      sendPhoneOtp: sendOtp,
      verifyPhoneOtp: verifyOtp,
      signInDemo: signInDemo,
    ),
    act: (bloc) => bloc.add(
      const OtpSubmitted(phoneNumber: '+14158904421', code: '123456'),
    ),
    expect: () => [
      const LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.authenticated, user: user),
    ],
  );

  blocTest<LoginBloc, LoginState>(
    'emits loading then failure on OtpSubmitted error',
    setUp: () {
      when(() => verifyOtp(any()))
          .thenAnswer((_) async => const Err(AuthFailure('Invalid code')));
    },
    build: () => LoginBloc(
      sendPhoneOtp: sendOtp,
      verifyPhoneOtp: verifyOtp,
      signInDemo: signInDemo,
    ),
    act: (bloc) => bloc.add(
      const OtpSubmitted(phoneNumber: '+14158904421', code: '000000'),
    ),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        failure: AuthFailure('Invalid code'),
      ),
    ],
  );
}
