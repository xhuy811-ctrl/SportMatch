import 'package:sportmatch/features/admins/role_management/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';
import '../../domain/repositories/user_management_repository.dart';
import '../datasources/firebase_user_management_datasource.dart';

class FirebaseUserManagementRepository implements UserManagementRepository {
  const FirebaseUserManagementRepository(this._datasource);

  final FirebaseUserManagementDatasource _datasource;

  @override
  Stream<List<UserEntity>> watchUsers() => _datasource.watchUsers();

  @override
  Stream<List<RoleEntity>> watchRoles() => _datasource.watchRoles();

  @override
  Future<UserEntity?> getUser(String uid) => _datasource.getUser(uid);

  @override
  Future<RoleEntity?> getRole(String roleId) => _datasource.getRole(roleId);

  @override
  Future<void> assignUserRole(String uid, String roleId) =>
      _datasource.assignUserRole(uid, roleId);
}
