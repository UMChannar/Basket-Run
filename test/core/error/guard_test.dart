import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/guard.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('guard', () {
    test('returns Ok when action succeeds', () async {
      final result = await guard(() async => 42);
      expect(result, const Ok<int>(42));
      expect(result.isOk, isTrue);
    });

    test('maps AuthException to AuthFailure', () async {
      final result = await guard<int>(
        () async => throw const AuthException('Invalid OTP'),
      );
      expect(result, const Err<int>(AuthFailure('Invalid OTP')));
    });

    test('maps ValidationException to ValidationFailure', () async {
      final result = await guard<int>(
        () async => throw const ValidationException('Min order not met'),
      );
      expect(result, const Err<int>(ValidationFailure('Min order not met')));
    });

    test('maps NotFoundException to NotFoundFailure', () async {
      final result = await guard<int>(
        () async => throw const NotFoundException('Product not found'),
      );
      expect(result, const Err<int>(NotFoundFailure('Product not found')));
    });

    test('maps CacheException to CacheFailure', () async {
      final result = await guard<int>(
        () async => throw const CacheException('DB read failed'),
      );
      expect(result, const Err<int>(CacheFailure('DB read failed')));
    });

    test(
      'maps unknown errors to UnexpectedFailure without leaking text',
      () async {
        final result = await guard<int>(
          () async => throw StateError('raw internal state error'),
        );
        expect(result.isErr, isTrue);
        final err = result as Err<int>;
        expect(err.failure, isA<UnexpectedFailure>());
        expect(err.failure.message, isNot(contains('raw internal')));
      },
    );
  });
}
