import 'package:flutter/material.dart';

import '../../../../auth/domain/entities/permission_entity.dart';
import '../../../../auth/domain/entities/role_entity.dart';
import '../providers/admin_management_controller.dart';
import 'admin_error_banner.dart';

class RoleFormDialog extends StatefulWidget {
  const RoleFormDialog({required this.controller, this.role, super.key});

  final RoleEntity? role;
  final AdminManagementController controller;

  @override
  State<RoleFormDialog> createState() => _RoleFormDialogState();
}

class _RoleFormDialogState extends State<RoleFormDialog> {
  final _formKey = GlobalKey<FormState>();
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
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      await widget.controller.saveRole(
        RoleEntity(
          id: widget.role?.id ?? '',
          name: _nameController.text,
          description: _descriptionController.text,
          permissionIds: Set.unmodifiable(_permissionIds),
        ),
      );
      if (!mounted) return;
      if (widget.controller.errorMessage == null) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _selectAllPermissions() {
    setState(() => _permissionIds.addAll(PermissionEntity.ids));
  }

  void _selectManagementPermissions(String resourceId) {
    const managementActions = {
      PermissionAction.create,
      PermissionAction.update,
      PermissionAction.delete,
    };

    setState(() {
      _permissionIds.addAll(
        PermissionEntity.catalog
            .where(
              (permission) =>
                  permission.resourceId == resourceId &&
                  managementActions.contains(permission.action),
            )
            .map((permission) => permission.id),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.role == null ? 'Tạo vai trò' : 'Chỉnh sửa vai trò'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Tên vai trò',
                      ),
                      validator: (value) => value?.trim().isNotEmpty == true
                          ? null
                          : 'Vui lòng nhập tên vai trò.',
                    ),
                    TextField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(labelText: 'Mô tả'),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Quyền hạn',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _selectAllPermissions,
                    icon: const Icon(Icons.select_all),
                    label: const Text('Chọn toàn bộ quyền'),
                  ),
                ],
              ),
              ...PermissionEntity.resources.map((resource) {
                final permissions = PermissionEntity.catalog
                    .where((permission) => permission.resourceId == resource.id)
                    .toList();
                final selectedCount = permissions
                    .where((permission) => _permissionIds.contains(permission.id))
                    .length;

                return ExpansionTile(
                  key: ValueKey('role-permissions-${resource.id}'),
                  title: Text(resource.name),
                  subtitle: Text('$selectedCount/${permissions.length} quyền'),
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () =>
                            _selectManagementPermissions(resource.id),
                        icon: const Icon(Icons.rule),
                        label: const Text('Chọn Thêm/Sửa/Xóa'),
                      ),
                    ),
                    ...permissions.map(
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
                  ],
                );
              }),
              AnimatedBuilder(
                animation: widget.controller,
                builder: (context, _) {
                  final errorMessage = widget.controller.errorMessage;
                  return errorMessage == null
                      ? const SizedBox.shrink()
                      : AdminErrorBanner(message: errorMessage);
                },
              ),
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
