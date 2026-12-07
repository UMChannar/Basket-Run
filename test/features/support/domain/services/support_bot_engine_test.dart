import 'package:basket_run/features/support/domain/entities/support_message.dart';
import 'package:basket_run/features/support/domain/services/support_bot_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SupportBotEngine', () {
    test('matches order tracking intent and attaches orderStatus card', () {
      final reply = SupportBotEngine.respond(
        prompt: 'Where is my order?',
        activeOrderNumber: 'BR-1048',
        activeSlotWindow: 'Today, 4:00 – 6:00 PM',
      );
      expect(reply.cardType, SupportCardType.orderStatus);
      expect(reply.text, contains('Order #BR-1048'));
    });

    test('matches slot reschedule intent and attaches rescheduleSlot card', () {
      final reply = SupportBotEngine.respond(prompt: 'Change delivery slot');
      expect(reply.cardType, SupportCardType.rescheduleSlot);
    });

    test(
      'matches missing/damaged item intent and attaches refundCredit card',
      () {
        final reply = SupportBotEngine.respond(prompt: 'Report missing item');
        expect(reply.cardType, SupportCardType.refundCredit);
      },
    );

    test('matches human escalation intent and flags createsTicket', () {
      final reply = SupportBotEngine.respond(prompt: 'Speak to human');
      expect(reply.cardType, SupportCardType.ticketCreated);
      expect(reply.createsTicket, isTrue);
    });

    test('returns helpful fallback for unknown prompts', () {
      final reply = SupportBotEngine.respond(prompt: 'Hello there');
      expect(reply.cardType, SupportCardType.none);
      expect(reply.createsTicket, isFalse);
    });
  });
}
