import 'package:flutter/material.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';
import '../providers/user_management_controller.dart';

class AdminUsersSection extends StatelessWidget {
  const AdminUsersSection({required this.controller, super.key});

  final UserManagementController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Người dùng (${controller.users.length})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (controller.users.isEmpty)
              const Text('Chưa có hồ sơ người dùng.')
            else
              ...controller.users.map(
                (user) => _UserRoleTile(
                  user: user,
                  roles: controller.roles,
                  canChangeRole:
                      controller.canUpdateUsers && controller.canViewRoles,
                  onRoleChanged: (roleId) {
                    if (roleId != null) {
                      controller.assignUserRole(user.uid, roleId);
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UserRoleTile extends StatelessWidget {
  const _UserRoleTile({
    required this.user,
    required this.roles,
    required this.canChangeRole,
    required this.onRoleChanged,
  });

  final UserEntity user;
  final List<RoleEntity> roles;
  final bool canChangeRole;
  final ValueChanged<String?> onRoleChanged;

  @override
  Widget build(BuildContext context) {
    final hasCurrentRole = roles.any((role) => role.id == user.roleId);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        user.displayName?.trim().isNotEmpty == true
            ? user.displayName!
            : user.email ?? user.uid,
      ),
      subtitle: Text(user.email ?? user.uid),
      trailing: canChangeRole
          ? DropdownButton<String>(
              value: hasCurrentRole ? user.roleId : null,
              hint: const Text('Chọn vai trò'),
              onChanged: roles.isEmpty ? null : onRoleChanged,
              items: roles
                  .map(
                    (role) => DropdownMenuItem(
                      value: role.id,
                      child: Text(role.name),
                    ),
                  )
                  .toList(),
            )
          : Text(
              hasCurrentRole
                  ? roles.firstWhere((role) => role.id == user.roleId).name
                  : user.roleId,
            ),
    );
  }
}
