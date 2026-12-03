import 'package:flutter/material.dart';

class SportMatchHeader extends StatelessWidget implements PreferredSizeWidget {
  const SportMatchHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
          child: CircleAvatar(
            backgroundColor: colorScheme.secondaryContainer,
            child: Icon(
              Icons.person_outline,
              color: colorScheme.onSecondaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}
