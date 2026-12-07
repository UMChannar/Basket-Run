import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/support/domain/entities/support_message.dart';
import 'package:basket_run/features/support/domain/usecases/support_usecases.dart';
import 'package:basket_run/features/support/presentation/bloc/support_chat_bloc.dart';
import 'package:basket_run/features/tracking/domain/usecases/orders_usecases.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWatchMessages extends Mock implements WatchSupportMessages {}

class _MockSendPrompt extends Mock implements SendSupportPrompt {}

class _MockGetLatestActiveOrder extends Mock implements GetLatestActiveOrder {}

void main() {
  late _MockWatchMessages watchMessages;
  late _MockSendPrompt sendPrompt;
  late _MockGetLatestActiveOrder getLatestActiveOrder;

  final greeting = SupportMessage(
    id: 'm1',
    sender: SupportSender.bot,
    text: 'Hi! How can I help?',
    createdAt: DateTime.utc(2026, 12, 7),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SendSupportPromptParams(prompt: 'hi'));
  });

  setUp(() {
    watchMessages = _MockWatchMessages();
    sendPrompt = _MockSendPrompt();
    getLatestActiveOrder = _MockGetLatestActiveOrder();
  });

  blocTest<SupportChatBloc, SupportChatState>(
    'loads active order context and streams messages on SupportChatStarted',
    setUp: () {
      when(() => getLatestActiveOrder(any()))
          .thenAnswer((_) async => const Ok(null));
      when(() => watchMessages(any()))
          .thenAnswer((_) => Stream.value(Ok([greeting])));
    },
    build: () => SupportChatBloc(
      watchMessages: watchMessages,
      sendPrompt: sendPrompt,
      getLatestActiveOrder: getLatestActiveOrder,
    ),
    act: (bloc) => bloc.add(const SupportChatStarted()),
    expect: () => [
      const SupportChatState(status: SupportChatStatus.loading),
      SupportChatState(status: SupportChatStatus.success, messages: [greeting]),
    ],
  );
}
