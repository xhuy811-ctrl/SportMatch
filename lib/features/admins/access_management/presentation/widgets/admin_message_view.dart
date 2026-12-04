import 'package:flutter/material.dart';

class AdminMessageView extends StatelessWidget {
  const AdminMessageView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}
