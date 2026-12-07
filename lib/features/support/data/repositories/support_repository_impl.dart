import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/guard.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/support/data/datasources/support_local_data_source.dart';
import 'package:basket_run/features/support/domain/entities/support_message.dart';
import 'package:basket_run/features/support/domain/repositories/support_repository.dart';

final class SupportRepositoryImpl implements SupportRepository {
  const SupportRepositoryImpl(this._local);

  final SupportLocalDataSource _local;

  @override
  Stream<Result<List<SupportMessage>>> watchMessages() {
    return _local
        .watchMessages()
        .map<Result<List<SupportMessage>>>(
          (models) => Ok(models.map((m) => m.toEntity()).toList()),
        )
        .handleError(
          (_) => const Err<List<SupportMessage>>(
            CacheFailure('Unable to load support messages.'),
          ),
        );
  }

  @override
  Future<Result<void>> sendUserPrompt({
    required String prompt,
    String? activeOrderId,
    String? activeOrderNumber,
    String? activeSlotWindow,
  }) => guard(
    () => _local.sendUserPrompt(
      prompt: prompt,
      activeOrderId: activeOrderId,
      activeOrderNumber: activeOrderNumber,
      activeSlotWindow: activeSlotWindow,
    ),
  );
}
