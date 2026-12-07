import 'package:sportmatch/features/admins/role_management/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';

abstract class RoleManagementRepository {
  Stream<List<RoleEntity>> watchRoles();
  Future<UserEntity?> getUser(String uid);
  Future<RoleEntity?> getRole(String roleId);
  Future<RoleEntity> saveRole(RoleEntity role);
  Future<void> deleteRole(String roleId);
}
