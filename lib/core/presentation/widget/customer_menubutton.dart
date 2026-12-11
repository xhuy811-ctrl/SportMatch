import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sportmatch/core/routing/app_routes.dart';

class CustomerMenuButton extends StatelessWidget
    implements PreferredSizeWidget {
  final String uid;
  final int currentIndex;

  const CustomerMenuButton({
    super.key,
    required this.uid,
    required this.currentIndex,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: PopupMenuButton<int>(
        tooltip: 'Menu',
        icon: const Icon(Icons.menu_rounded, size: 30),
        onSelected: (index) => context.go(_routeFor(index)),
        itemBuilder: (_) => [
          for (var index = 0; index < _items.length; index++)
            PopupMenuItem(
              value: index,
              child: Row(
                children: [
                  Icon(
                    _items[index].icon,
                    color: index == currentIndex
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Text(_items[index].label),
                ],
              ),
            ),
        ],
      ),
      title: const Text(
        'SportMatch',
        style: TextStyle(
          color: Color(0xFF1D4ED8),
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
      ),
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 1,
    );
  }

  String _routeFor(int index) => switch (index) {
    0 => AppRoutes.home,
    1 => '${AppRoutes.saved}/$uid',
    2 => '${AppRoutes.history}/$uid',
    3 => '${AppRoutes.courts}/$uid',
    4 => '${AppRoutes.ranking}/$uid',
    _ => AppRoutes.home,
  };
}

const _items = [
  _MenuItem('Khám phá', Icons.home_outlined),
  _MenuItem('Tìm đối thủ', Icons.group_outlined),
  _MenuItem('Trận đấu của tôi', Icons.calendar_month_outlined),
  _MenuItem('Sân thể thao', Icons.sports_tennis_outlined),
  _MenuItem('Bảng xếp hạng', Icons.emoji_events_outlined),
];

class _MenuItem {
  final String label;
  final IconData icon;

  const _MenuItem(this.label, this.icon);
}
