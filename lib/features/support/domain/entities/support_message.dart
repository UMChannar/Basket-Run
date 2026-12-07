import 'package:equatable/equatable.dart';

enum SupportSender { user, bot }

enum SupportCardType {
  none,
  orderStatus,
  rescheduleSlot,
  refundCredit,
  ticketCreated;

  static SupportCardType fromDb(String? raw) => switch (raw) {
    'order_status' => SupportCardType.orderStatus,
    'reschedule_slot' => SupportCardType.rescheduleSlot,
    'refund_credit' => SupportCardType.refundCredit,
    'ticket_created' => SupportCardType.ticketCreated,
    _ => SupportCardType.none,
  };

  String? get dbValue => switch (this) {
    SupportCardType.none => null,
    SupportCardType.orderStatus => 'order_status',
    SupportCardType.rescheduleSlot => 'reschedule_slot',
    SupportCardType.refundCredit => 'refund_credit',
    SupportCardType.ticketCreated => 'ticket_created',
  };
}

class SupportMessage extends Equatable {
  const SupportMessage({
    required this.id,
    this.orderId,
    required this.sender,
    required this.text,
    this.cardType = SupportCardType.none,
    this.cardPayload,
    required this.createdAt,
  });

  final String id;
  final String? orderId;
  final SupportSender sender;
  final String text;
  final SupportCardType cardType;
  final String? cardPayload;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    orderId,
    sender,
    text,
    cardType,
    cardPayload,
    createdAt,
  ];
}
