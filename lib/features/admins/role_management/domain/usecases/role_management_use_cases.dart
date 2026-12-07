import 'package:sportmatch/features/admins/role_management/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';
import '../repositories/role_management_repository.dart';

class RoleManagementUseCases {
  const RoleManagementUseCases(this._repository);

  final RoleManagementRepository _repository;

  Stream<List<RoleEntity>> watchRoles() => _repository.watchRoles();
  Future<UserEntity?> getUser(String uid) => _repository.getUser(uid);
  Future<RoleEntity?> getRole(String roleId) => _repository.getRole(roleId);
  Future<RoleEntity> saveRole(RoleEntity role) => _repository.saveRole(role);
  Future<void> deleteRole(String roleId) => _repository.deleteRole(roleId);
}
