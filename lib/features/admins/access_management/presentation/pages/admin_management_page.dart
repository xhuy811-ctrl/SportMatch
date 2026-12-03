import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../auth/domain/entities/permission_entity.dart';
import '../../../../auth/domain/entities/role_entity.dart';
import '../../../../auth/domain/entities/user_entity.dart';
import '../providers/admin_management_controller.dart';

enum AdminManagementSection { users, roles }

class AdminManagementPage extends StatelessWidget {
  final AdminManagementSection section;

  const AdminManagementPage({
    this.section = AdminManagementSection.users,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AdminManagementController>();

    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null &&
        !controller.canAccessAdministration) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(controller.errorMessage!, textAlign: TextAlign.center),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (controller.errorMessage != null)
          _ErrorBanner(message: controller.errorMessage!),
        if (section == AdminManagementSection.users && controller.canViewUsers)
          _UsersSection(controller: controller),
        if (section == AdminManagementSection.users &&
            !controller.canViewUsers)
          const _NoPermission(message: 'Bạn không có quyền xem người dùng.'),
        if (section == AdminManagementSection.roles &&
            controller.canAccessRoles)
          _RolesSection(controller: controller),
        if (section == AdminManagementSection.roles &&
            !controller.canAccessRoles)
          const _NoPermission(message: 'Bạn không có quyền quản lý vai trò.'),
        if (section == AdminManagementSection.roles &&
            controller.canSyncPermissions)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: controller.syncAuthorizationCatalog,
              icon: const Icon(Icons.sync),
              label: const Text('Đồng bộ danh mục quyền'),
            ),
          ),
      ],
    );
  }
}

class _UsersSection extends StatelessWidget {
  final AdminManagementController controller;

  const _UsersSection({required this.controller});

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
  final UserEntity user;
  final List<RoleEntity> roles;
  final bool canChangeRole;
  final ValueChanged<String?> onRoleChanged;

  const _UserRoleTile({
    required this.user,
    required this.roles,
    required this.canChangeRole,
    required this.onRoleChanged,
  });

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
                    (role) =>
                        DropdownMenuItem(value: role.id, child: Text(role.name)),
                  )
                  .toList(),
            )
          : Text(hasCurrentRole ? roles.firstWhere((r) => r.id == user.roleId).name : user.roleId),
    );
  }
}

class _RolesSection extends StatelessWidget {
  final AdminManagementController controller;

  const _RolesSection({required this.controller});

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
                (role) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(role.name),
                  subtitle: Text(
                    '${role.description}\n${role.permissionIds.length} quyền'
                    '${role.isSystem ? ' · Hệ thống' : ''}',
                  ),
                  isThreeLine: true,
                  trailing: role.isSystem ||
                          (!controller.canUpdateRoles &&
                              !controller.canDeleteRoles)
                      ? null
                      : PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'edit') {
                              _showRoleForm(context, role: role);
                            } else if (action == 'delete') {
                              controller.deleteRole(role.id);
                            }
                          },
                          itemBuilder: (context) => [
                            if (controller.canUpdateRoles)
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Chỉnh sửa'),
                              ),
                            if (controller.canDeleteRoles)
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Xóa'),
                              ),
                          ],
                        ),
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
          _RoleFormDialog(role: role, onSave: controller.saveRole),
    );
  }
}

class _RoleFormDialog extends StatefulWidget {
  final RoleEntity? role;
  final Future<void> Function(RoleEntity role) onSave;

  const _RoleFormDialog({required this.onSave, this.role});

  @override
  State<_RoleFormDialog> createState() => _RoleFormDialogState();
}

class _RoleFormDialogState extends State<_RoleFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final Set<String> _permissionIds;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.role?.name);
    _descriptionController = TextEditingController(
      text: widget.role?.description,
    );
    _permissionIds = {...?widget.role?.permissionIds};
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || _nameController.text.trim().isEmpty) return;
    setState(() => _isSaving = true);
    await widget.onSave(
      RoleEntity(
        id: widget.role?.id ?? '',
        name: _nameController.text,
        description: _descriptionController.text,
        permissionIds: Set.unmodifiable(_permissionIds),
      ),
    );
    if (!mounted) return;
    final controller = context.read<AdminManagementController>();
    if (controller.errorMessage == null) Navigator.of(context).pop();
    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AdminManagementController>();

    return AlertDialog(
      title: Text(widget.role == null ? 'Tạo vai trò' : 'Chỉnh sửa vai trò'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên vai trò'),
              ),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Mô tả'),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Quyền hạn',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ...PermissionEntity.catalog.map(
                (permission) => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _permissionIds.contains(permission.id),
                  title: Text(permission.name),
                  subtitle: Text(permission.description),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (selected) {
                    setState(() {
                      if (selected == true) {
                        _permissionIds.add(permission.id);
                      } else {
                        _permissionIds.remove(permission.id);
                      }
                    });
                  },
                ),
              ),
              if (controller.errorMessage != null)
                _ErrorBanner(message: controller.errorMessage!),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Lưu'),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
      ),
    );
  }

  class _NoPermission extends StatelessWidget {
    final String message;

    const _NoPermission({required this.message});

    @override
    Widget build(BuildContext context) => Center(child: Text(message));
  }
}
