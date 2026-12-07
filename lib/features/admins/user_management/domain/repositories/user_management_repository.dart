import '../../../../auth/domain/entities/role_entity.dart';
import '../../../../auth/domain/entities/user_entity.dart';

abstract class UserManagementRepository {
  Stream<List<UserEntity>> watchUsers();
  Stream<List<RoleEntity>> watchRoles();
  Future<UserEntity?> getUser(String uid);
  Future<RoleEntity?> getRole(String roleId);
  Future<void> assignUserRole(String uid, String roleId);
}
