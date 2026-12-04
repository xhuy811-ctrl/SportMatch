import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/admin_management_controller.dart';
import '../widgets/admin_error_banner.dart';
import '../widgets/admin_message_view.dart';
import '../widgets/admin_roles_section.dart';
import '../widgets/admin_users_section.dart';
import '../widgets/permission_catalog_sync_button.dart';

enum AdminManagementSection { users, roles }

class AdminManagementPage extends StatelessWidget {
  const AdminManagementPage({
    this.section = AdminManagementSection.users,
    super.key,
  });

  final AdminManagementSection section;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AdminManagementController>();

    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null &&
        !controller.canAccessAdministration) {
      return AdminMessageView(message: controller.errorMessage!);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (controller.errorMessage != null)
          AdminErrorBanner(message: controller.errorMessage!),
        if (section == AdminManagementSection.users)
          controller.canViewUsers
              ? AdminUsersSection(controller: controller)
              : const AdminMessageView(
                  message: 'Bạn không có quyền xem người dùng.',
                ),
        if (section == AdminManagementSection.roles)
          controller.canAccessRoles
              ? AdminRolesSection(controller: controller)
              : const AdminMessageView(
                  message: 'Bạn không có quyền quản lý vai trò.',
                ),
        if (section == AdminManagementSection.roles &&
            controller.canSyncPermissions)
          PermissionCatalogSyncButton(controller: controller),
      ],
    );
  }
}
