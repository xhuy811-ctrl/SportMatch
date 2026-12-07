import '../../../../auth/domain/entities/role_entity.dart';
import '../../../../auth/domain/entities/user_entity.dart';
import '../repositories/user_management_repository.dart';

class UserManagementUseCases {
  const UserManagementUseCases(this._repository);

  final UserManagementRepository _repository;

  Stream<List<UserEntity>> watchUsers() => _repository.watchUsers();
  Stream<List<RoleEntity>> watchRoles() => _repository.watchRoles();
  Future<UserEntity?> getUser(String uid) => _repository.getUser(uid);
  Future<RoleEntity?> getRole(String roleId) => _repository.getRole(roleId);
  Future<void> assignUserRole(String uid, String roleId) =>
      _repository.assignUserRole(uid, roleId);
}
