import 'package:flutter_test/flutter_test.dart';
import 'package:sportmatch/features/admins/role_management/domain/repositories/role_management_repository.dart';
import 'package:sportmatch/features/admins/role_management/domain/usecases/role_management_use_cases.dart';
import 'package:sportmatch/features/admins/role_management/presentation/providers/role_management_controller.dart';
import 'package:sportmatch/features/admins/user_management/domain/repositories/user_management_repository.dart';
import 'package:sportmatch/features/admins/user_management/domain/usecases/user_management_use_cases.dart';
import 'package:sportmatch/features/admins/user_management/presentation/providers/user_management_controller.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';

void main() {
  test('user management controller loads its users and roles', () async {
    final repository = _AdminFeatureRepository();
    final controller = UserManagementController(
      UserManagementUseCases(repository),
      currentUserId: 'admin-1',
    );
    addTearDown(controller.dispose);

    await controller.load();
    await Future<void>.delayed(Duration.zero);

    expect(controller.canViewUsers, isTrue);
    expect(controller.users.single.uid, 'admin-1');
    expect(controller.roles.single.id, 'admin');
  });

  test('role management controller loads its role catalog', () async {
    final repository = _AdminFeatureRepository();
    final controller = RoleManagementController(
      RoleManagementUseCases(repository),
      currentUserId: 'admin-1',
    );
    addTearDown(controller.dispose);

    await controller.load();
    await Future<void>.delayed(Duration.zero);

    expect(controller.canAccessRoles, isTrue);
    expect(controller.roles.single.id, 'admin');
  });
}

class _AdminFeatureRepository
    implements UserManagementRepository, RoleManagementRepository {
  final _user = const UserEntity(uid: 'admin-1', roleId: 'admin');
  final _role = RoleEntity.admin;

  @override
  Stream<List<UserEntity>> watchUsers() => Stream.value([_user]);

  @override
  Stream<List<RoleEntity>> watchRoles() => Stream.value([_role]);

  @override
  Future<UserEntity?> getUser(String uid) async => _user;

  @override
  Future<RoleEntity?> getRole(String roleId) async => _role;

  @override
  Future<void> assignUserRole(String uid, String roleId) async {}

  @override
  Future<RoleEntity> saveRole(RoleEntity role) async => role;

  @override
  Future<void> deleteRole(String roleId) async {}

}
