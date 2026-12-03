import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/app_routes.dart';

class SportMatchBottomNav extends StatelessWidget {
  const SportMatchBottomNav({
    required this.currentPath,
    required this.roleId,
    super.key,
  });

  final String currentPath;
  final String roleId;

  @override
  Widget build(BuildContext context) {
    final (destinations, routes) = switch (roleId) {
      'admin' => (
        const [
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Người dùng',
          ),
          NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined),
            selectedIcon: Icon(Icons.admin_panel_settings),
            label: 'Vai trò',
          ),
        ],
        const [AppRoutes.admin, AppRoutes.adminRoles],
      ),
      'host' => (
        const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Quản lý sân',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Đặt sân',
          ),
        ],
        const [AppRoutes.hostCourts, AppRoutes.hostBookings],
      ),
      _ => (
        const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Khám phá',
          ),
          NavigationDestination(icon: Icon(Icons.sports), label: 'Tìm đối thủ'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Lịch sử'),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on),
            label: 'Đặt sân',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard),
            label: 'Xếp hạng',
          ),
        ],
        const [
          AppRoutes.home,
          AppRoutes.findMatch,
          AppRoutes.matchHistory,
          AppRoutes.bookCourt,
          AppRoutes.leaderboard,
        ],
      ),
    };
    final currentIndex = routes.indexOf(currentPath);
    final selectedIndex = currentIndex < 0 ? 0 : currentIndex;

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) => context.go(routes[index]),
      destinations: destinations,
    );
  }
}
