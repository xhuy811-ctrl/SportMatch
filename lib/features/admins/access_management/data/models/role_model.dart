import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../auth/domain/entities/permission_entity.dart';
import '../../../../auth/domain/entities/role_entity.dart';

class RoleModel extends RoleEntity {
  const RoleModel({
    required super.id,
    required super.name,
    required super.description,
    required super.permissionIds,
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
      permissionIds: PermissionIds.normalize(
        (data['permissionIds'] as List<dynamic>? ?? const []).whereType<String>(),
      ),
      isSystem: data['isSystem'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  factory RoleModel.fromEntity(RoleEntity role) => RoleModel(
    id: role.id,
    name: role.name,
    description: role.description,
    permissionIds: role.permissionIds,
    isSystem: role.isSystem,
    createdAt: role.createdAt,
  );

  Map<String, Object?> toFirestore({bool includeCreatedAt = false}) => {
    'name': name,
    'description': description,
    'permissionIds': permissionIds.toList()..sort(),
    'isSystem': isSystem,
    'updatedAt': FieldValue.serverTimestamp(),
    if (includeCreatedAt) 'createdAt': FieldValue.serverTimestamp(),
  };
}
