// This is a basic Flutter widget test for SportMatch.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sportmatch/app.dart';
import 'package:sportmatch/core/provider/theme_provider.dart';

void main() {
  testWidgets('SportMatch app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [ChangeNotifierProvider(create: (_) => ThemeProvider())],
        child: const MyApp(),
      ),
    );

    expect(find.text('Trang khám phá'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none), findsOneWidget);
    expect(
      tester.getCenter(find.byIcon(Icons.person_outline)).dx,
      greaterThan(tester.getCenter(find.byIcon(Icons.notifications_none)).dx),
    );

    await tester.tap(find.text('Tìm đối thủ'));
    await tester.pumpAndSettle();
    expect(find.text('Trang tìm đối thủ'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none), findsOneWidget);

    await tester.tap(find.text('Lịch sử'));
    await tester.pumpAndSettle();
    expect(find.text('Lịch sử trận đấu của tôi'), findsOneWidget);

    await tester.tap(find.text('Đặt sân'));
    await tester.pumpAndSettle();
    expect(find.text('Trang đặt sân'), findsOneWidget);

    await tester.tap(find.text('Xếp hạng'));
    await tester.pumpAndSettle();
    expect(find.text('Bảng xếp hạng'), findsOneWidget);
  });
}
