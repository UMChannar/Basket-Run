import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/utils/app_logger.dart';

Future<Result<T>> guard<T>(Future<T> Function() action) async {
  try {
    final result = await action();
    return Ok(result);
  } on AuthException catch (e, st) {
    AppLogger.error('AuthException caught', error: e, stackTrace: st);
    return Err(AuthFailure(e.message));
  } on ValidationException catch (e, st) {
    AppLogger.error('ValidationException caught', error: e, stackTrace: st);
    return Err(ValidationFailure(e.message));
  } on NotFoundException catch (e, st) {
    AppLogger.error('NotFoundException caught', error: e, stackTrace: st);
    return Err(NotFoundFailure(e.message));
  } on CacheException catch (e, st) {
    AppLogger.error('CacheException caught', error: e, stackTrace: st);
    return Err(CacheFailure(e.message));
  } catch (e, st) {
    AppLogger.error('Unexpected error caught', error: e, stackTrace: st);
    return const Err(
      UnexpectedFailure('Something went wrong. Please try again.'),
    );
  }
}
