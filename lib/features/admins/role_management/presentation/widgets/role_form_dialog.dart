import 'package:flutter/material.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';
import '../providers/role_management_controller.dart';
import 'role_error_banner.dart';

class RoleFormDialog extends StatefulWidget {
  const RoleFormDialog({required this.controller, this.role, super.key});

  final RoleEntity? role;
  final RoleManagementController controller;

  @override
  State<RoleFormDialog> createState() => _RoleFormDialogState();
}

class _RoleFormDialogState extends State<RoleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final Set<String> _permissions;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.role?.name);
    _descriptionController = TextEditingController(
      text: widget.role?.description,
    );
    _permissions = {...?widget.role?.permissions};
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
          permissions: Set.unmodifiable(_permissions),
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

  bool? _selectionState(Iterable<String> permissionIds) {
    final ids = permissionIds.toList();
    final selectedCount = ids.where(_permissions.contains).length;
    if (selectedCount == 0) return false;
    if (selectedCount == ids.length) return true;
    return null;
  }

  void _setPermissionsSelected(Iterable<String> permissionIds, bool selected) {
    setState(() {
      if (selected) {
        _permissions.addAll(permissionIds);
      } else {
        _permissions.removeAll(permissionIds);
      }
    });
  }

  void _togglePermissionsSelection(Iterable<String> permissionIds) {
    final shouldSelect = _selectionState(permissionIds) != true;
    _setPermissionsSelected(permissionIds, shouldSelect);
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        tristate: true,
                        value: _selectionState(PermissionEntity.ids),
                        onChanged: (_) =>
                            _togglePermissionsSelection(PermissionEntity.ids),
                      ),
                      const Text('Tất cả'),
                    ],
                  ),
                ],
              ),
              ...PermissionEntity.resources.map((resource) {
                final permissions = PermissionEntity.catalog
                    .where((permission) => permission.resourceId == resource.id)
                    .toList();
                final selectedCount = permissions
                    .where((permission) => _permissions.contains(permission.id))
                    .length;

                return ExpansionTile(
                  key: ValueKey('role-permissions-${resource.id}'),
                  title: Text(resource.name),
                  subtitle: Text('$selectedCount/${permissions.length} quyền'),
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      tristate: true,
                      value: _selectionState(
                        permissions.map((permission) => permission.id),
                      ),
                      title: const Text('Ch\u1ECDn t\u1EA5t c\u1EA3 quy\u1EC1n'),
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: (_) => _togglePermissionsSelection(
                        permissions.map((permission) => permission.id),
                      ),
                    ),
                    ...permissions.map(
                      (permission) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _permissions.contains(permission.id),
                        title: Text(permission.name),
                        subtitle: Text(permission.description),
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (selected) {
                          setState(() {
                            if (selected == true) {
                              _permissions.add(permission.id);
                            } else {
                              _permissions.remove(permission.id);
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
                      : RoleErrorBanner(message: errorMessage);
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
