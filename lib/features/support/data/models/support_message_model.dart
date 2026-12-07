import 'package:basket_run/features/support/domain/entities/support_message.dart';

final class SupportMessageModel {
  const SupportMessageModel({
    required this.id,
    this.orderId,
    required this.sender,
    required this.text,
    this.cardType,
    this.cardPayload,
    required this.createdAtMs,
  });

  factory SupportMessageModel.fromMap(Map<String, Object?> map) {
    return SupportMessageModel(
      id: map['id']! as String,
      orderId: map['order_id'] as String?,
      sender: map['sender']! as String,
      text: map['text']! as String,
      cardType: map['card_type'] as String?,
      cardPayload: map['card_payload'] as String?,
      createdAtMs: map['created_at']! as int,
    );
  }

  final String id;
  final String? orderId;
  final String sender;
  final String text;
  final String? cardType;
  final String? cardPayload;
  final int createdAtMs;

  SupportMessage toEntity() => SupportMessage(
    id: id,
    orderId: orderId,
    sender: sender == 'user' ? SupportSender.user : SupportSender.bot,
    text: text,
    cardType: SupportCardType.fromDb(cardType),
    cardPayload: cardPayload,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true),
  );
}
