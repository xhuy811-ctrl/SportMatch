import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../auth/data/models/user_model.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';
import '../models/role_model.dart';

class FirebaseRoleManagementDatasource {
  FirebaseRoleManagementDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _roles =>
      _firestore.collection('roles');
  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');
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

  Future<RoleEntity> saveRole(RoleEntity role) async {
    final isNew = role.id.isEmpty;
    final document = isNew ? _roles.doc() : _roles.doc(role.id);
    final roleToSave = RoleModel(
      id: document.id,
      name: role.name.trim(),
      description: role.description.trim(),
      permissions: role.permissions,
      isSystem: false,
      createdAt: role.createdAt,
    );

    await document.set(
      roleToSave.toFirestore(
        includeCreatedAt: isNew,
        removeLegacyPermissionFields: !isNew,
      ),
      SetOptions(merge: true),
    );
    return roleToSave;
  }

  Future<void> deleteRole(String roleId) async {
    final roleDocument = _roles.doc(roleId);
    final role = await roleDocument.get();
    if (!role.exists) return;
    if (role.data()?['isSystem'] == true) {
      throw StateError('System roles cannot be deleted.');
    }

    final assignedUsers = await _users
        .where('roleId', isEqualTo: roleId)
        .limit(1)
        .get();
    if (assignedUsers.docs.isNotEmpty) {
      throw StateError('A role assigned to users cannot be deleted.');
    }

    await roleDocument.delete();
  }

}
