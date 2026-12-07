import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../auth/data/models/user_model.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';
import '../models/assignable_role_model.dart';

class FirebaseUserManagementDatasource {
  FirebaseUserManagementDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');
  CollectionReference<Map<String, dynamic>> get _roles =>
      _firestore.collection('roles');

  Stream<List<UserEntity>> watchUsers() => _users
      .orderBy('email')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(UserModel.fromDocument).toList());

  Stream<List<RoleEntity>> watchRoles() => _roles
      .orderBy('name')
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map(AssignableRoleModel.fromDocument).toList(),
      );

  Future<RoleEntity?> getRole(String roleId) async {
    final snapshot = await _roles.doc(roleId).get();
    return snapshot.exists ? AssignableRoleModel.fromDocument(snapshot) : null;
  }

  Future<UserEntity?> getUser(String uid) async {
    final snapshot = await _users.doc(uid).get();
    return snapshot.exists ? UserModel.fromDocument(snapshot) : null;
  }

  Future<void> assignUserRole(String uid, String roleId) async {
    final role = await _roles.doc(roleId).get();
    if (!role.exists) {
      throw StateError('The selected role was not found.');
    }

    await _users.doc(uid).update({
      'roleId': roleId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
