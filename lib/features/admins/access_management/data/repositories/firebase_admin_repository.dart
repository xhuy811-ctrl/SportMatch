import '../../../../auth/domain/entities/permission_entity.dart';
import '../../../../auth/domain/entities/role_entity.dart';
import '../../../../auth/domain/entities/user_entity.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/firebase_admin_datasource.dart';

class FirebaseAdminRepository implements AdminRepository {
  final FirebaseAdminDatasource _datasource;

  const FirebaseAdminRepository(this._datasource);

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

  @override
  Future<RoleEntity> saveRole(RoleEntity role) => _datasource.saveRole(role);

  @override
  Future<void> deleteRole(String roleId) => _datasource.deleteRole(roleId);

  @override
  Future<void> syncAuthorizationCatalog({
    required List<PermissionEntity> permissions,
    required List<RoleEntity> systemRoles,
  }) => _datasource.syncAuthorizationCatalog(
    permissions: permissions,
    systemRoles: systemRoles,
  );
}
