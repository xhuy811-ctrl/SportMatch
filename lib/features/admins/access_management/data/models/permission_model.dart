import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../auth/domain/entities/permission_entity.dart';

class PermissionModel extends PermissionEntity {
  const PermissionModel({
    required super.id,
    required super.name,
    required super.description,
  });

  factory PermissionModel.fromEntity(PermissionEntity permission) =>
      PermissionModel(
        id: permission.id,
        name: permission.name,
        description: permission.description,
      );

  Map<String, Object?> toFirestore() => {
    'name': name,
    'description': description,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
