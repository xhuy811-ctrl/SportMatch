import 'package:sportmatch/features/admins/role_management/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';
import '../../domain/repositories/role_management_repository.dart';
import '../datasources/firebase_role_management_datasource.dart';

class FirebaseRoleManagementRepository implements RoleManagementRepository {
  const FirebaseRoleManagementRepository(this._datasource);

  final FirebaseRoleManagementDatasource _datasource;

  @override
  Stream<List<RoleEntity>> watchRoles() => _datasource.watchRoles();

  @override
  Future<UserEntity?> getUser(String uid) => _datasource.getUser(uid);

  @override
  Future<RoleEntity?> getRole(String roleId) => _datasource.getRole(roleId);

  @override
  Future<RoleEntity> saveRole(RoleEntity role) => _datasource.saveRole(role);

  @override
  Future<void> deleteRole(String roleId) => _datasource.deleteRole(roleId);
}
