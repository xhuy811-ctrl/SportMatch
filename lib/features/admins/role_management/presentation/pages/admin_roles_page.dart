import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/role_management_controller.dart';
import '../widgets/admin_roles_section.dart';

class AdminRolesPage extends StatelessWidget {
  const AdminRolesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RoleManagementController>();
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.errorMessage != null && !controller.canAccessRoles) {
      return Center(child: Text(controller.errorMessage!));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (controller.errorMessage != null)
          Text(controller.errorMessage!),
        if (controller.canAccessRoles)
          AdminRolesSection(controller: controller)
        else
          const Text('You do not have permission to manage roles.'),
      ],
    );
  }
}
