import 'package:flutter_test/flutter_test.dart';
import 'package:sportmatch/features/admins/access_management/domain/repositories/admin_repository.dart';
import 'package:sportmatch/features/admins/access_management/domain/usecases/admin_management_use_cases.dart';
import 'package:sportmatch/features/admins/access_management/presentation/providers/admin_management_controller.dart';
import 'package:sportmatch/features/auth/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/auth/domain/entities/role_entity.dart';
import 'package:sportmatch/features/auth/domain/entities/user_entity.dart';

void main() {
  test('player cannot use user or role administration actions', () async {
    final repository = _FakeAdminRepository(
      currentUser: const UserEntity(uid: 'player-1', roleId: 'player'),
      currentRole: RoleEntity.player,
    );
    final controller = AdminManagementController(
      AdminManagementUseCases(repository),
      currentUserId: 'player-1',
    );
    addTearDown(controller.dispose);

    await controller.load();
    await controller.assignUserRole('player-2', 'host');
    await controller.saveRole(
      const RoleEntity(
        id: '',
        name: 'Custom',
        description: '',
        permissionIds: {},
      ),
    );

    expect(controller.canManageUsers, isFalse);
    expect(controller.canManageRoles, isFalse);
    expect(repository.assignedRole, isNull);
    expect(repository.savedRole, isNull);
    expect(controller.errorMessage, contains('quyền quản lý vai trò'));
  });

  test('admin can sync the hard-coded permission and role catalogs', () async {
    final repository = _FakeAdminRepository(
      currentUser: const UserEntity(uid: 'admin-1', roleId: 'admin'),
      currentRole: RoleEntity.admin,
    );
    final controller = AdminManagementController(
      AdminManagementUseCases(repository),
      currentUserId: 'admin-1',
    );
    addTearDown(controller.dispose);

    await controller.load();
    await controller.syncAuthorizationCatalog();

    expect(controller.canManageUsers, isTrue);
    expect(controller.canManageRoles, isTrue);
    expect(controller.canSyncPermissions, isTrue);
    expect(repository.syncedPermissions, PermissionEntity.catalog);
    expect(repository.syncedRoles, RoleEntity.systemRoles);
    expect(controller.errorMessage, isNull);
  });

  test('admin cannot remove their own access by changing their role', () async {
    final repository = _FakeAdminRepository(
      currentUser: const UserEntity(uid: 'admin-1', roleId: 'admin'),
      currentRole: RoleEntity.admin,
    );
    final controller = AdminManagementController(
      AdminManagementUseCases(repository),
      currentUserId: 'admin-1',
    );
    addTearDown(controller.dispose);

    await controller.load();
    await controller.assignUserRole('admin-1', 'player');

    expect(repository.assignedRole, isNull);
    expect(controller.errorMessage, contains('Không thể tự thay đổi'));
  });

  test(
    'verified configured super-admin email gets admin access directly',
    () async {
      final repository = _FakeAdminRepository(
        currentUser: const UserEntity(uid: 'super-admin-1', roleId: 'player'),
        currentRole: RoleEntity.player,
      );
      final controller = AdminManagementController(
        AdminManagementUseCases(repository),
        currentUserId: 'super-admin-1',
        currentUserEmail: 'ADMIN@123.COM',
        currentUserEmailVerified: true,
        superAdminEmail: 'admin@123.com',
      );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.canManageUsers, isTrue);
      expect(controller.canManageRoles, isTrue);
      expect(controller.canSyncPermissions, isTrue);
      expect(controller.errorMessage, isNull);
    },
  );

  test('unverified configured email does not get super-admin access', () async {
    final repository = _FakeAdminRepository(
      currentUser: const UserEntity(uid: 'super-admin-1', roleId: 'player'),
      currentRole: RoleEntity.player,
    );
    final controller = AdminManagementController(
      AdminManagementUseCases(repository),
      currentUserId: 'super-admin-1',
      currentUserEmail: 'admin@123.com',
      currentUserEmailVerified: false,
      superAdminEmail: 'admin@123.com',
    );
    addTearDown(controller.dispose);

    await controller.load();

    expect(controller.canManageUsers, isFalse);
    expect(controller.canManageRoles, isFalse);
    expect(controller.errorMessage, contains('không có quyền'));
  });
}

class _FakeAdminRepository implements AdminRepository {
  final UserEntity currentUser;
  final RoleEntity currentRole;
  String? assignedRole;
  RoleEntity? savedRole;
  List<PermissionEntity>? syncedPermissions;
  List<RoleEntity>? syncedRoles;

  _FakeAdminRepository({required this.currentUser, required this.currentRole});

  @override
  Future<void> assignUserRole(String uid, String roleId) async {
    assignedRole = roleId;
  }

  @override
  Future<void> deleteRole(String roleId) async {}

  @override
  Future<RoleEntity?> getRole(String roleId) async => currentRole;

  @override
  Future<UserEntity?> getUser(String uid) async => currentUser;

  @override
  Future<RoleEntity> saveRole(RoleEntity role) async {
    savedRole = role;
    return role;
  }

  @override
  Future<void> syncAuthorizationCatalog({
    required List<PermissionEntity> permissions,
    required List<RoleEntity> systemRoles,
  }) async {
    syncedPermissions = permissions;
    syncedRoles = systemRoles;
  }

  @override
  Stream<List<RoleEntity>> watchRoles() => Stream.value([currentRole]);

  @override
  Stream<List<UserEntity>> watchUsers() => Stream.value([currentUser]);
}
