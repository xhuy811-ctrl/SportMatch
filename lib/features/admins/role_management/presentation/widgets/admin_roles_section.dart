import 'package:flutter/material.dart';

import 'package:sportmatch/features/admins/role_management/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';
import '../providers/role_management_controller.dart';
import 'role_form_dialog.dart';

class AdminRolesSection extends StatelessWidget {
  const AdminRolesSection({required this.controller, super.key});

  final RoleManagementController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Vai trò (${controller.roles.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (controller.canCreateRoles)
                  FilledButton.icon(
                    onPressed: () => _showRoleForm(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Tạo vai trò'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (!controller.canViewRoles)
              const Text('Bạn không có quyền xem danh sách vai trò.')
            else if (controller.roles.isEmpty)
              const Text(
                'Chưa có vai trò. Hãy đồng bộ danh mục để tạo các vai trò mặc định.',
              )
            else
              ...controller.roles.map(
                (role) => _RoleTile(
                  role: role,
                  controller: controller,
                  onEdit: () => _showRoleForm(context, role: role),
                  onDelete: () => _confirmDeleteRole(context, role),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRoleForm(BuildContext context, {RoleEntity? role}) async {
    await showDialog<void>(
      context: context,
      builder: (context) =>
          RoleFormDialog(role: role, controller: controller),
    );
  }

  Future<void> _confirmDeleteRole(
    BuildContext context,
    RoleEntity role,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa vai trò?'),
        content: Text(
          'Bạn có chắc muốn xóa vai trò "${role.name}"? '
          'Không thể hoàn tác thao tác này. Vai trò đang được gán cho người '
          'dùng sẽ không thể xóa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Xóa vai trò'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && context.mounted) {
      await controller.deleteRole(role.id);
    }
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({
    required this.role,
    required this.controller,
    required this.onEdit,
    required this.onDelete,
  });

  final RoleEntity role;
  final RoleManagementController controller;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(role.name),
      subtitle: Text(
        '${role.description}\n${role.permissions.length} quyền'
        '${role.isSystem ? ' · Hệ thống' : ''}',
      ),
      isThreeLine: true,
      trailing: role.isSystem ||
              (!controller.canUpdateRoles && !controller.canDeleteRoles)
          ? null
          : PopupMenuButton<String>(
              onSelected: (action) {
                if (action == 'edit') {
                  onEdit();
                }
                if (action == 'delete') {
                  onDelete();
                }
              },
              itemBuilder: (context) => [
                if (controller.canUpdateRoles)
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Chỉnh sửa'),
                  ),
                if (controller.canDeleteRoles)
                  const PopupMenuItem(value: 'delete', child: Text('Xóa')),
              ],
            ),
    );
  }
}
