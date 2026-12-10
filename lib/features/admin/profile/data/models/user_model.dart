import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sportmatch/core/enum/app_enum.dart';
import 'package:sportmatch/features/admin/profile/domain/entities/user.dart';

// UserModel kế thừa User, thêm các phương thức chuyển đổi dữ liệu
class UserModel extends User {
  const UserModel({
    required super.uid,
    required super.displayName,
    required super.email,
    required super.emailVerified,
    required super.isActive,
    required super.phoneNumber,
    required super.photoUrl,
    required super.roles,
    required super.createdAt,
    required super.updatedAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? const {};
    return UserModel.fromMap(data, documentId: doc.id);
  }

  factory UserModel.fromMap(
    Map<String, dynamic> data, {
    required String documentId,
  }) {
    return UserModel(
      uid: data['uid'] as String? ?? documentId,
      displayName: data['displayName'] as String?,
      email: data['email'] as String? ?? '',
      emailVerified: data['emailVerified'] as bool? ?? false,
      isActive: data['isActive'] as bool? ?? true,
      phoneNumber: data['phoneNumber'] as String?,
      photoUrl: data['photoUrl'] as String?,
      roles: (data['roles'] as List<dynamic>? ?? const [])
          .map(AppRole.tryParse)
          .whereType<AppRole>()
          .toList(growable: false),
      createdAt: data['createdAt'] as Timestamp?,
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'displayName': displayName,
    'email': email,
    'emailVerified': emailVerified,
    'isActive': isActive,
    'phoneNumber': phoneNumber,
    'photoUrl': photoUrl,
    'roles': roles.map((role) => role.name).toList(growable: false),
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  factory UserModel.fromEntity(User e) => UserModel(
    uid: e.uid,
    displayName: e.displayName,
    email: e.email,
    emailVerified: e.emailVerified,
    isActive: e.isActive,
    phoneNumber: e.phoneNumber,
    photoUrl: e.photoUrl,
    roles: e.roles,
    createdAt: e.createdAt,
    updatedAt: e.updatedAt,
  );
}
