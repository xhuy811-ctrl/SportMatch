import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sportmatch/core/enum/app_enum.dart';

// Đây là lớp User Entity
class User {
  final String uid;
  final String? displayName;
  final String email;
  final bool emailVerified;
  final bool isActive;
  final String? phoneNumber;
  final String? photoUrl;
  final List<AppRole> roles;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const User({
    required this.uid,
    this.displayName,
    required this.email,
    this.emailVerified = false,
    this.isActive = true,
    this.phoneNumber,
    this.photoUrl,
    this.roles = const [],
    this.createdAt,
    this.updatedAt,
  });

  @override
  String toString() {
    return 'User(uid: $uid, displayName: $displayName, email: $email, '
        'emailVerified: $emailVerified, isActive: $isActive, '
        'phoneNumber: $phoneNumber, photoUrl: $photoUrl, roles: $roles, '
        'createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}
