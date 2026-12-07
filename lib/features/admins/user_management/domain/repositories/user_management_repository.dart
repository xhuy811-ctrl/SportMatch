import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';

abstract class UserManagementRepository {
  Stream<List<UserEntity>> watchUsers();
  Stream<List<RoleEntity>> watchRoles();
  Future<UserEntity?> getUser(String uid);
  Future<RoleEntity?> getRole(String roleId);
  Future<void> assignUserRole(String uid, String roleId);
}
