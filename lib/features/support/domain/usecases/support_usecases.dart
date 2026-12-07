import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/support/domain/entities/support_message.dart';
import 'package:basket_run/features/support/domain/repositories/support_repository.dart';
import 'package:equatable/equatable.dart';

class WatchSupportMessages
    implements StreamUseCase<List<SupportMessage>, NoParams> {
  const WatchSupportMessages(this._repository);

  final SupportRepository _repository;

  @override
  Stream<Result<List<SupportMessage>>> call(NoParams params) =>
      _repository.watchMessages();
}

final class SendSupportPromptParams extends Equatable {
  const SendSupportPromptParams({
    required this.prompt,
    this.activeOrderId,
    this.activeOrderNumber,
    this.activeSlotWindow,
  });

  final String prompt;
  final String? activeOrderId;
  final String? activeOrderNumber;
  final String? activeSlotWindow;

  @override
  List<Object?> get props => [
    prompt,
    activeOrderId,
    activeOrderNumber,
    activeSlotWindow,
  ];
}

class SendSupportPrompt implements UseCase<void, SendSupportPromptParams> {
  const SendSupportPrompt(this._repository);

  final SupportRepository _repository;

  @override
  Future<Result<void>> call(SendSupportPromptParams params) =>
      _repository.sendUserPrompt(
        prompt: params.prompt,
        activeOrderId: params.activeOrderId,
        activeOrderNumber: params.activeOrderNumber,
        activeSlotWindow: params.activeSlotWindow,
      );
}
