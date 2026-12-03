import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../auth/data/models/user_model.dart';
import '../../../../auth/domain/entities/permission_entity.dart';
import '../../../../auth/domain/entities/role_entity.dart';
import '../../../../auth/domain/entities/user_entity.dart';
import '../models/permission_model.dart';
import '../models/role_model.dart';

class FirebaseAdminDatasource {
  final FirebaseFirestore _firestore;

  FirebaseAdminDatasource(this._firestore);

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _roles =>
      _firestore.collection('roles');

  CollectionReference<Map<String, dynamic>> get _permissions =>
      _firestore.collection('permissions');

  Stream<List<UserEntity>> watchUsers() => _users
      .orderBy('email')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(UserModel.fromDocument).toList());

  Stream<List<RoleEntity>> watchRoles() => _roles
      .orderBy('name')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(RoleModel.fromDocument).toList());

  Future<UserEntity?> getUser(String uid) async {
    final snapshot = await _users.doc(uid).get();
    return snapshot.exists ? UserModel.fromDocument(snapshot) : null;
  }

  Future<RoleEntity?> getRole(String roleId) async {
    final snapshot = await _roles.doc(roleId).get();
    return snapshot.exists ? RoleModel.fromDocument(snapshot) : null;
  }

  Future<void> assignUserRole(String uid, String roleId) async {
    final role = await _roles.doc(roleId).get();
    if (!role.exists) {
      throw StateError('Không tìm thấy vai trò được chọn.');
    }

    await _users.doc(uid).update({
      'roleId': roleId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<RoleEntity> saveRole(RoleEntity role) async {
    final isNew = role.id.isEmpty;
    final document = isNew ? _roles.doc() : _roles.doc(role.id);
    final roleToSave = RoleModel(
      id: document.id,
      name: role.name.trim(),
      description: role.description.trim(),
      permissionIds: role.permissionIds,
      isSystem: false,
      createdAt: role.createdAt,
    );

    await document.set(
      roleToSave.toFirestore(includeCreatedAt: isNew),
      SetOptions(merge: true),
    );
    return roleToSave;
  }

  Future<void> deleteRole(String roleId) async {
    final roleDocument = _roles.doc(roleId);
    final role = await roleDocument.get();
    if (!role.exists) return;
    if (role.data()?['isSystem'] == true) {
      throw StateError('Không thể xóa vai trò hệ thống.');
    }

    final assignedUsers = await _users
        .where('roleId', isEqualTo: roleId)
        .limit(1)
        .get();
    if (assignedUsers.docs.isNotEmpty) {
      throw StateError('Không thể xóa vai trò đang được người dùng sử dụng.');
    }

    await roleDocument.delete();
  }

  Future<void> syncAuthorizationCatalog({
    required List<PermissionEntity> permissions,
    required List<RoleEntity> systemRoles,
  }) async {
    await _firestore.runTransaction((transaction) async {
      final roleSnapshots = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final role in systemRoles) {
        roleSnapshots[role.id] = await transaction.get(_roles.doc(role.id));
      }

      for (final permission in permissions) {
        final model = PermissionModel.fromEntity(permission);
        transaction.set(_permissions.doc(model.id), model.toFirestore());
      }

      for (final role in systemRoles) {
        if (roleSnapshots[role.id]?.exists != true) {
          final model = RoleModel.fromEntity(role);
          transaction.set(
            _roles.doc(model.id),
            model.toFirestore(includeCreatedAt: true),
          );
        }
      }
    });
  }
}
