import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final String? phone;
  final String role;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const User({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.phone,
    this.role = 'USER',
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, email, fullName, avatarUrl, phone, role, createdAt, updatedAt];
}