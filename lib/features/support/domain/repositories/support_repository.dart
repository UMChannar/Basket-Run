import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/support/domain/entities/support_message.dart';

abstract interface class SupportRepository {
  Stream<Result<List<SupportMessage>>> watchMessages();
  Future<Result<void>> sendUserPrompt({
    required String prompt,
    String? activeOrderId,
    String? activeOrderNumber,
    String? activeSlotWindow,
  });
}
