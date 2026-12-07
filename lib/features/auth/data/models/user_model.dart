import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    super.email,
    super.displayName,
    super.photoUrl,
    super.phoneNumber,
    super.roleId,
    super.isActive,
    super.emailVerified,
    super.createdAt,
  });

  factory UserModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) {
      throw StateError('User profile ${document.id} has no data.');
    }

    return UserModel(
      uid: document.id,
      email: data['email'] as String?,
      displayName: data['displayName'] as String?,
      photoUrl: data['photoUrl'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      roleId: data['roleId'] as String? ?? 'player',
      isActive: data['isActive'] as bool? ?? true,
      emailVerified: data['emailVerified'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, Object?> toFirestore() => {
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
    'phoneNumber': phoneNumber,
    'roleId': roleId,
    'isActive': isActive,
    'emailVerified': emailVerified,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
