import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportmatch/core/presentation/theme/app_theme.dart';
import 'package:sportmatch/core/providers/theme_provider.dart';
import 'package:sportmatch/core/routing/app_go_router.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return MaterialApp(
                title: 'SportMatch',
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeProvider.themeMode,
                debugShowCheckedModeBanner: false,
                home: const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
              );
            }

            if (snapshot.hasError) {
              return MaterialApp(
                title: 'SportMatch',
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeProvider.themeMode,
                debugShowCheckedModeBanner: false,
                home: Scaffold(
                  body: Center(
                    child: Text(
                      'Không thể khôi phục phiên đăng nhập: ${snapshot.error}',
                    ),
                  ),
                ),
              );
            }

            final streamUser = snapshot.data;
            return MaterialApp.router(
              title: 'SportMatch',
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeProvider.themeMode,
              debugShowCheckedModeBanner: false,
              routerConfig: AppGoRouter.router,
              builder: (context, child) {
                final currentUser = FirebaseAuth.instance.currentUser;
                if (currentUser?.uid != streamUser?.uid) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                return child ?? const SizedBox.shrink();
              },
            );
          },
        );
      },
    );
  }
}
