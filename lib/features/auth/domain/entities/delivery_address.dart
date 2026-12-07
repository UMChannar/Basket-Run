import 'package:equatable/equatable.dart';

class DeliveryAddress extends Equatable {
  const DeliveryAddress({
    required this.id,
    required this.userId,
    required this.label,
    required this.street,
    required this.city,
    this.notes,
    required this.isDefault,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String label;
  final String street;
  final String city;
  final String? notes;
  final bool isDefault;
  final DateTime createdAt;

  String get shortSummary => '$label · $street';

  DeliveryAddress copyWith({
    String? id,
    String? userId,
    String? label,
    String? street,
    String? city,
    String? notes,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return DeliveryAddress(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      label: label ?? this.label,
      street: street ?? this.street,
      city: city ?? this.city,
      notes: notes ?? this.notes,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    label,
    street,
    city,
    notes,
    isDefault,
    createdAt,
  ];
}
