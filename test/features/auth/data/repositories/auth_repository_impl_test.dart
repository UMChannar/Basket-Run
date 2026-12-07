import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:basket_run/features/auth/data/models/app_user_model.dart';
import 'package:basket_run/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:basket_run/features/auth/domain/entities/app_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

void main() {
  late _MockAuthLocalDataSource local;
  late AuthRepositoryImpl repo;

  setUp(() {
    local = _MockAuthLocalDataSource();
    repo = AuthRepositoryImpl(local);
  });

  final sampleModel = AppUserModel(
    id: 'user_1',
    name: 'Usama',
    phone: '+14158904421',
    createdAtMs: DateTime.utc(2026, 12, 1).millisecondsSinceEpoch,
    updatedAtMs: DateTime.utc(2026, 12, 1).millisecondsSinceEpoch,
  );

  test('verifyPhoneOtp returns Ok(AppUser) on success', () async {
    when(
      () => local.verifyPhoneOtp(phoneNumber: '+14158904421', code: '123456'),
    ).thenAnswer((_) async => sampleModel);

    final result = await repo.verifyPhoneOtp(
      phoneNumber: '+14158904421',
      code: '123456',
    );

    expect(result, Ok(sampleModel.toEntity()));
  });

  test('verifyPhoneOtp maps AuthException to AuthFailure', () async {
    when(() => local.verifyPhoneOtp(phoneNumber: '+14158904421', code: '000'))
        .thenThrow(const AuthException('Invalid code'));

    final result = await repo.verifyPhoneOtp(
      phoneNumber: '+14158904421',
      code: '000',
    );

    expect(result, const Err<AppUser>(AuthFailure('Invalid code')));
  });
}
