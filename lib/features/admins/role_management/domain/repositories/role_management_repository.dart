import '../../../../auth/domain/entities/role_entity.dart';
import '../../../../auth/domain/entities/user_entity.dart';

abstract class RoleManagementRepository {
  Stream<List<RoleEntity>> watchRoles();
  Future<UserEntity?> getUser(String uid);
  Future<RoleEntity?> getRole(String roleId);
  Future<RoleEntity> saveRole(RoleEntity role);
  Future<void> deleteRole(String roleId);
}
