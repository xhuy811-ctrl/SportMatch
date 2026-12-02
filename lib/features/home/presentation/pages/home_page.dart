
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/provider/theme_provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SportMatch',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.dark_mode_outlined),
            onPressed: () {
              context.read<ThemeProvider>().toggleTheme();
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.sports_soccer,
              size: 90,
              color: Color(0xFF172554),
            ),
            const SizedBox(height: 20),
            const Text(
              'Chào mừng đến với SportMatch!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'Tìm đồng đội - Kết nối đam mê thể thao',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
