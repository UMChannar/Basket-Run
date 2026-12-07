import 'package:basket_run/features/support/domain/entities/support_message.dart';
import 'package:equatable/equatable.dart';

class SupportBotReply extends Equatable {
  const SupportBotReply({
    required this.text,
    this.cardType = SupportCardType.none,
    this.cardPayload,
    this.createsTicket = false,
  });

  final String text;
  final SupportCardType cardType;
  final String? cardPayload;
  final bool createsTicket;

  @override
  List<Object?> get props => [text, cardType, cardPayload, createsTicket];
}

/// Pure deterministic intent engine for Basket Buddy Support Bot.
abstract final class SupportBotEngine {
  static SupportBotReply respond({
    required String prompt,
    String? activeOrderNumber,
    String? activeSlotWindow,
  }) {
    final q = prompt.trim().toLowerCase();
    final orderLabel = activeOrderNumber != null
        ? 'Order #$activeOrderNumber'
        : 'your latest order';
    final slotLabel = activeSlotWindow ?? 'Today, 4:00 – 6:00 PM';

    if (q.contains('where') || q.contains('track') || q.contains('status')) {
      return SupportBotReply(
        text:
            '$orderLabel is currently being packed with fresh items and is right on track for $slotLabel.',
        cardType: SupportCardType.orderStatus,
        cardPayload: '$orderLabel · $slotLabel',
      );
    }

    if (q.contains('slot') ||
        q.contains('reschedule') ||
        q.contains('time') ||
        q.contains('window')) {
      return SupportBotReply(
        text:
            'No problem! Since $orderLabel hasn’t left the store yet, you can switch to another 2-hour delivery window below:',
        cardType: SupportCardType.rescheduleSlot,
        cardPayload: 'Today 6–8 PM · Tomorrow 10–12 PM',
      );
    }

    if (q.contains('missing') ||
        q.contains('damaged') ||
        q.contains('refund') ||
        q.contains('wrong')) {
      return SupportBotReply(
        text:
            'Sorry about that! I’ve verified $orderLabel and issued an instant credit to your Basket Run wallet.',
        cardType: SupportCardType.refundCredit,
        cardPayload: r'$3.80 instant wallet credit',
      );
    }

    if (q.contains('sub') || q.contains('replace') || q.contains('stock')) {
      return const SupportBotReply(
        text: 'You can set per-item substitution rules (Similar brand, Refund, or Call me first) directly in your Basket or Reusable Lists.',
      );
    }

    if (q.contains('human') || q.contains('agent') || q.contains('ticket')) {
      return SupportBotReply(
        text:
            'I’ve escalated $orderLabel to a live grocery specialist. Average response time is under 2 minutes.',
        cardType: SupportCardType.ticketCreated,
        cardPayload: 'Ticket #SUP-409 · Live Specialist Assigned',
        createsTicket: true,
      );
    }

    return SupportBotReply(
      text:
          'I can help you track $orderLabel, reschedule a delivery slot, report a missing item, or connect you with a human agent. Tap a quick topic below!',
    );
  }
}
