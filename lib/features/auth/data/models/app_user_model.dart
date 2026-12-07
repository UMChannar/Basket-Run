import 'package:basket_run/features/auth/domain/entities/app_user.dart';

final class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  factory AppUserModel.fromMap(Map<String, Object?> map) {
    return AppUserModel(
      id: map['id']! as String,
      name: map['name']! as String,
      phone: map['phone']! as String,
      email: map['email'] as String?,
      createdAtMs: map['created_at']! as int,
      updatedAtMs: map['updated_at']! as int,
    );
  }

  factory AppUserModel.fromEntity(AppUser user) {
    return AppUserModel(
      id: user.id,
      name: user.name,
      phone: user.phone,
      email: user.email,
      createdAtMs: user.createdAt.toUtc().millisecondsSinceEpoch,
      updatedAtMs: user.updatedAt.toUtc().millisecondsSinceEpoch,
    );
  }

  final String id;
  final String name;
  final String phone;
  final String? email;
  final int createdAtMs;
  final int updatedAtMs;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'created_at': createdAtMs,
    'updated_at': updatedAtMs,
  };

  AppUser toEntity() => AppUser(
    id: id,
    name: name,
    phone: phone,
    email: email,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMs, isUtc: true),
  );
}
