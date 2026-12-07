import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/support/domain/entities/support_message.dart';
import 'package:basket_run/features/support/domain/usecases/support_usecases.dart';
import 'package:basket_run/features/tracking/domain/entities/order.dart';
import 'package:basket_run/features/tracking/domain/usecases/orders_usecases.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class SupportChatEvent extends Equatable {
  const SupportChatEvent();

  @override
  List<Object?> get props => [];
}

final class SupportChatStarted extends SupportChatEvent {
  const SupportChatStarted({this.initialTopic});

  final String? initialTopic;

  @override
  List<Object?> get props => [initialTopic];
}

final class SupportPromptSubmitted extends SupportChatEvent {
  const SupportPromptSubmitted(this.prompt);

  final String prompt;

  @override
  List<Object?> get props => [prompt];
}

enum SupportChatStatus { initial, loading, success, failure }

final class SupportChatState extends Equatable {
  const SupportChatState({
    this.status = SupportChatStatus.initial,
    this.messages = const [],
    this.activeOrder,
    this.failure,
  });

  final SupportChatStatus status;
  final List<SupportMessage> messages;
  final GroceryOrder? activeOrder;
  final Failure? failure;

  SupportChatState copyWith({
    SupportChatStatus? status,
    List<SupportMessage>? messages,
    GroceryOrder? activeOrder,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return SupportChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      activeOrder: activeOrder ?? this.activeOrder,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, messages, activeOrder, failure];
}

class SupportChatBloc extends Bloc<SupportChatEvent, SupportChatState> {
  SupportChatBloc({
    required this._watchMessages,
    required this._sendPrompt,
    required this._getLatestActiveOrder,
  }) : super(const SupportChatState()) {
    on<SupportChatStarted>(_onStarted, transformer: restartable());
    on<SupportPromptSubmitted>(_onSubmitted, transformer: sequential());
  }

  final WatchSupportMessages _watchMessages;
  final SendSupportPrompt _sendPrompt;
  final GetLatestActiveOrder _getLatestActiveOrder;

  Future<void> _onStarted(
    SupportChatStarted event,
    Emitter<SupportChatState> emit,
  ) async {
    emit(state.copyWith(status: SupportChatStatus.loading, clearFailure: true));

    final activeResult = await _getLatestActiveOrder(const NoParams());
    final activeOrder = switch (activeResult) {
      Ok(:final value) => value,
      Err() => null,
    };
    emit(state.copyWith(activeOrder: activeOrder));

    if (event.initialTopic != null && event.initialTopic!.trim().isNotEmpty) {
      await _sendPrompt(
        SendSupportPromptParams(
          prompt: event.initialTopic!,
          activeOrderId: activeOrder?.id,
          activeOrderNumber: activeOrder?.orderNumber,
          activeSlotWindow: activeOrder != null
              ? '${activeOrder.slotDate}, ${activeOrder.slotWindow}'
              : null,
        ),
      );
    }

    await emit.forEach<Result<List<SupportMessage>>>(
      _watchMessages(const NoParams()),
      onData: (result) => switch (result) {
        Ok(:final value) => state.copyWith(
          status: SupportChatStatus.success,
          messages: value,
          clearFailure: true,
        ),
        Err(:final failure) => state.copyWith(
          status: SupportChatStatus.failure,
          failure: failure,
        ),
      },
    );
  }

  Future<void> _onSubmitted(
    SupportPromptSubmitted event,
    Emitter<SupportChatState> emit,
  ) async {
    final active = state.activeOrder;
    final result = await _sendPrompt(
      SendSupportPromptParams(
        prompt: event.prompt,
        activeOrderId: active?.id,
        activeOrderNumber: active?.orderNumber,
        activeSlotWindow: active != null
            ? '${active.slotDate}, ${active.slotWindow}'
            : null,
      ),
    );
    if (result case Err(:final failure)) {
      emit(state.copyWith(status: SupportChatStatus.failure, failure: failure));
    }
  }
}
