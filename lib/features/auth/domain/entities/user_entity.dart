import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final String? phoneNumber;
  final String roleId;
  final bool isActive;
  final bool emailVerified;
  final DateTime? createdAt;

  const UserEntity({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    this.phoneNumber,
    this.roleId = 'player',
    this.isActive = true,
    this.emailVerified = false,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
    uid,
    email,
    displayName,
    photoUrl,
    phoneNumber,
    roleId,
    isActive,
    emailVerified,
    createdAt,
  ];
}
