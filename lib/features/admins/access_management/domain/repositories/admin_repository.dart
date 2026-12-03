import '../../../../auth/domain/entities/permission_entity.dart';
import '../../../../auth/domain/entities/role_entity.dart';
import '../../../../auth/domain/entities/user_entity.dart';

abstract class AdminRepository {
  Stream<List<UserEntity>> watchUsers();
  Stream<List<RoleEntity>> watchRoles();
  Future<UserEntity?> getUser(String uid);
  Future<RoleEntity?> getRole(String roleId);
  Future<void> assignUserRole(String uid, String roleId);
  Future<RoleEntity> saveRole(RoleEntity role);
  Future<void> deleteRole(String roleId);
  Future<void> syncAuthorizationCatalog({
    required List<PermissionEntity> permissions,
    required List<RoleEntity> systemRoles,
  });
}
