import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:sportmatch/core/provider/current_user_role_provider.dart';
import 'package:sportmatch/core/routing/app_routes.dart';
import 'package:sportmatch/features/auth/data/auth_session_storage.dart';

enum _HeaderMenuAction { accountInfo, signOut }

class SportMatchHeader extends StatelessWidget implements PreferredSizeWidget {
  const SportMatchHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;

    return AppBar(
      title: const Text('SportMatch'),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: const Icon(
            Icons.notifications_none,
            semanticLabel: 'Thông báo',
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 16),
          child: PopupMenuButton<_HeaderMenuAction>(
            tooltip: 'Tài khoản',
            onSelected: (action) {
              switch (action) {
                case _HeaderMenuAction.accountInfo:
                  _showAccountInfo(context, user);
                  break;
                case _HeaderMenuAction.signOut:
                  _signOut(context);
                  break;
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _HeaderMenuAction.accountInfo,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.account_circle_outlined),
                  title: Text('Thông tin tài khoản'),
                ),
              ),
              PopupMenuItem(
                value: _HeaderMenuAction.signOut,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.logout),
                  title: Text('Đăng xuất'),
                ),
              ),
            ],
            child: CircleAvatar(
              backgroundColor: colorScheme.secondaryContainer,
              backgroundImage: user?.photoURL?.isNotEmpty == true
                  ? NetworkImage(user!.photoURL!)
                  : null,
              child: user?.photoURL?.isNotEmpty == true
                  ? null
                  : Icon(
                      Icons.person_outline,
                      color: colorScheme.onSecondaryContainer,
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAccountInfo(BuildContext context, User? user) async {
    final roleId = context.read<CurrentUserRoleProvider>().roleId;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Thông tin tài khoản'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AccountInfoRow(
              label: 'Tên hiển thị',
              value: user?.displayName?.trim().isNotEmpty == true
                  ? user!.displayName!.trim()
                  : 'Chưa cập nhật',
            ),
            _AccountInfoRow(label: 'Email', value: user?.email ?? 'Chưa có'),
            _AccountInfoRow(label: 'Vai trò', value: roleId ?? 'Chưa xác định'),
            _AccountInfoRow(
              label: 'Email đã xác minh',
              value: user?.emailVerified == true ? 'Có' : 'Chưa',
            ),
            if (user != null) _AccountInfoRow(label: 'UID', value: user.uid),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    Object? storageError;
    try {
      await AuthSessionStorage().clearAll();
    } catch (error) {
      storageError = error;
    }

    try {
      if (Firebase.apps.isNotEmpty) {
        await FirebaseAuth.instance.signOut();
      }
      if (!context.mounted) return;
      context.go(AppRoutes.login);
      if (storageError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Đã đăng xuất, nhưng chưa xóa được dữ liệu phiên đã lưu.',
            ),
          ),
        );
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể đăng xuất: $error')),
      );
    }
  }
}

class _AccountInfoRow extends StatelessWidget {
  const _AccountInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 2),
          SelectableText(value),
        ],
      ),
    );
  }
}
