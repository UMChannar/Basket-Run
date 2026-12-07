import 'package:equatable/equatable.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

final class PhoneOtpRequested extends LoginEvent {
  const PhoneOtpRequested(this.phoneNumber);

  final String phoneNumber;

  @override
  List<Object?> get props => [phoneNumber];
}

final class OtpSubmitted extends LoginEvent {
  const OtpSubmitted({required this.phoneNumber, required this.code});

  final String phoneNumber;
  final String code;

  @override
  List<Object?> get props => [phoneNumber, code];
}

final class DemoSignInRequested extends LoginEvent {
  const DemoSignInRequested();
}
