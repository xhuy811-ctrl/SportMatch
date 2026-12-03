import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sportmatch/core/presentation/bottom_navigation/sportmatch_bottom_nav.dart';
import 'package:sportmatch/core/routing/app_routes.dart';

void main() {
  testWidgets('admin sees user and role destinations', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          bottomNavigationBar: SportMatchBottomNav(
            currentPath: AppRoutes.admin,
            roleId: 'admin',
          ),
        ),
      ),
    );

    expect(find.text('Người dùng'), findsOneWidget);
    expect(find.text('Vai trò'), findsOneWidget);
    expect(find.text('Khám phá'), findsNothing);
  });

  testWidgets('host sees court and booking management destinations', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          bottomNavigationBar: SportMatchBottomNav(
            currentPath: AppRoutes.hostCourts,
            roleId: 'host',
          ),
        ),
      ),
    );

    expect(find.text('Quản lý sân'), findsOneWidget);
    expect(find.text('Đặt sân'), findsOneWidget);
    expect(find.text('Khám phá'), findsNothing);
  });
}
