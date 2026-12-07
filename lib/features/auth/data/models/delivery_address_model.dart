import 'package:basket_run/features/auth/domain/entities/delivery_address.dart';

final class DeliveryAddressModel {
  const DeliveryAddressModel({
    required this.id,
    required this.userId,
    required this.label,
    required this.street,
    required this.city,
    this.notes,
    required this.isDefault,
    required this.createdAtMs,
  });

  factory DeliveryAddressModel.fromMap(Map<String, Object?> map) {
    return DeliveryAddressModel(
      id: map['id']! as String,
      userId: map['user_id']! as String,
      label: map['label']! as String,
      street: map['street']! as String,
      city: map['city']! as String,
      notes: map['notes'] as String?,
      isDefault: (map['is_default']! as int) == 1,
      createdAtMs: map['created_at']! as int,
    );
  }

  final String id;
  final String userId;
  final String label;
  final String street;
  final String city;
  final String? notes;
  final bool isDefault;
  final int createdAtMs;

  Map<String, Object?> toMap() => {
    'id': id,
    'user_id': userId,
    'label': label,
    'street': street,
    'city': city,
    'notes': notes,
    'is_default': isDefault ? 1 : 0,
    'created_at': createdAtMs,
  };

  DeliveryAddress toEntity() => DeliveryAddress(
    id: id,
    userId: userId,
    label: label,
    street: street,
    city: city,
    notes: notes,
    isDefault: isDefault,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true),
  );
}
