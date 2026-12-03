import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/app_routes.dart';

class SportMatchBottomNav extends StatelessWidget {
  const SportMatchBottomNav({required this.currentPath, super.key});

  final String currentPath;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = switch (currentPath) {
      AppRoutes.findMatch => 1,
      AppRoutes.matchHistory => 2,
      AppRoutes.bookCourt => 3,
      AppRoutes.leaderboard => 4,
      _ => 0,
    };

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        final destination = switch (index) {
          0 => AppRoutes.home,
          1 => AppRoutes.findMatch,
          2 => AppRoutes.matchHistory,
          3 => AppRoutes.bookCourt,
          4 => AppRoutes.leaderboard,
          _ => AppRoutes.home,
        };
        context.go(destination);
      },
      destinations: const [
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
    );
  }
}
