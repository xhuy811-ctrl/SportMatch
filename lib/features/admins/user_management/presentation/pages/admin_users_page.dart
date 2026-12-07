import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_management_controller.dart';
import '../widgets/admin_users_section.dart';

class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<UserManagementController>();
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.errorMessage != null &&
        !controller.canAccessAdministration) {
      return Center(child: Text(controller.errorMessage!));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (controller.errorMessage != null)
          Text(controller.errorMessage!),
        if (controller.canViewUsers)
          AdminUsersSection(controller: controller)
        else
          const Text('You do not have permission to view users.'),
      ],
    );
  }
}
