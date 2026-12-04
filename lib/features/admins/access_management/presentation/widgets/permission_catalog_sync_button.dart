import 'package:flutter/material.dart';

import '../providers/admin_management_controller.dart';

class PermissionCatalogSyncButton extends StatelessWidget {
  const PermissionCatalogSyncButton({required this.controller, super.key});

  final AdminManagementController controller;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: OutlinedButton.icon(
      onPressed: controller.syncAuthorizationCatalog,
      icon: const Icon(Icons.sync),
      label: const Text('Đồng bộ danh mục quyền'),
    ),
  );
}
