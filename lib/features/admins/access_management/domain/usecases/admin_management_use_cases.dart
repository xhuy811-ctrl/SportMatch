import '../../../../auth/domain/entities/permission_entity.dart';
import '../../../../auth/domain/entities/role_entity.dart';
import '../../../../auth/domain/entities/user_entity.dart';
import '../repositories/admin_repository.dart';

class AdminManagementUseCases {
  final AdminRepository _repository;

  const AdminManagementUseCases(this._repository);

  Stream<List<UserEntity>> watchUsers() => _repository.watchUsers();

  Stream<List<RoleEntity>> watchRoles() => _repository.watchRoles();

  Future<UserEntity?> getUser(String uid) => _repository.getUser(uid);

  Future<RoleEntity?> getRole(String roleId) => _repository.getRole(roleId);

  Future<void> assignUserRole(String uid, String roleId) =>
      _repository.assignUserRole(uid, roleId);

  Future<RoleEntity> saveRole(RoleEntity role) => _repository.saveRole(role);

  Future<void> deleteRole(String roleId) => _repository.deleteRole(roleId);

  Future<void> syncAuthorizationCatalog() =>
      _repository.syncAuthorizationCatalog(
        permissions: PermissionEntity.catalog,
        systemRoles: RoleEntity.systemRoles,
      );
}
