import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sportmatch/core/routing/app_routes.dart';

class CustomerBottomNav extends StatefulWidget {
  final int initialIndex;
  final String uid;

  const CustomerBottomNav({
    super.key,
    required this.initialIndex,
    required this.uid,
  });

  @override
  State<CustomerBottomNav> createState() => _CustomerBottomNavState();
}

class _CustomerBottomNavState extends State<CustomerBottomNav> {
  late int currentIndex;

  final List<_BottomNavItem> _items = const [
    _BottomNavItem(label: 'Khám phá', icon: Icons.home_outlined),
    _BottomNavItem(label: 'Tìm đối thủ', icon: Icons.group_outlined),
    _BottomNavItem(
      label: 'Trận đấu của tôi',
      icon: Icons.calendar_month_outlined,
    ),
    _BottomNavItem(
      label: 'Sân thể thao',
      icon: Icons.sports_tennis_outlined,
    ),
    _BottomNavItem(
      label: 'Bảng xếp hạng',
      icon: Icons.emoji_events_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  @override
  void didUpdateWidget(covariant CustomerBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      currentIndex = widget.initialIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedColor = theme.colorScheme.primary;

    return Material(
      color: theme.colorScheme.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = currentIndex == index;

              return Expanded(
                child: InkWell(
                  onTap: () => _onItemTapped(context, index),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          size: 23,
                          color: isSelected
                              ? selectedColor
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? selectedColor
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  void _onItemTapped(BuildContext context, int index) {
    if (index != currentIndex) {
      setState(() {
        currentIndex = index;
      });
    }

    switch (index) {
      case 0:
        context.go(AppRoutes.home);
        break;
      case 1:
        context.go('${AppRoutes.saved}/${widget.uid}');
        break;
      case 2:
        context.go('${AppRoutes.history}/${widget.uid}');
        break;
      case 3:
        context.go('${AppRoutes.courts}/${widget.uid}');
        break;
      case 4:
        context.go('${AppRoutes.ranking}/${widget.uid}');
        break;
    }
  }
}

class _BottomNavItem {
  final String label;
  final IconData icon;

  const _BottomNavItem({
    required this.label,
    required this.icon,
  });
}
