import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sportmatch/features/admins/role_management/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';

class RoleModel extends RoleEntity {
  const RoleModel({
    required super.id,
    required super.name,
    required super.description,
    required super.permissions,
    super.isSystem,
    super.createdAt,
  });

  factory RoleModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) {
      throw StateError('Role ${document.id} has no data.');
    }

    return RoleModel(
      id: document.id,
      name: data['name'] as String? ?? document.id,
      description: data['description'] as String? ?? '',
      permissions: PermissionIds.normalize(
        ((data['permissions'] as List<dynamic>?) ??
                (data['permissionKeys'] as List<dynamic>?) ??
                (data['permissionIds'] as List<dynamic>? ?? const []))
            .whereType<String>(),
      ),
      isSystem: data['isSystem'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, Object?> toFirestore({
    bool includeCreatedAt = false,
    bool removeLegacyPermissionFields = false,
  }) => {
    'name': name,
    'description': description,
    'permissions': permissions.toList()..sort(),
    if (removeLegacyPermissionFields) 'permissionIds': FieldValue.delete(),
    if (removeLegacyPermissionFields) 'permissionKeys': FieldValue.delete(),
    'isSystem': isSystem,
    'updatedAt': FieldValue.serverTimestamp(),
    if (includeCreatedAt) 'createdAt': FieldValue.serverTimestamp(),
  };
}
