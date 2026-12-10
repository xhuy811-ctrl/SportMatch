// // This is a basic Flutter widget test for SportMatch.

// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:provider/provider.dart';
// import 'package:sportmatch/app.dart';
// import 'package:sportmatch/core/routing/app_go_router.dart';
// import 'package:sportmatch/core/routing/app_routes.dart';

// void main() {
//   testWidgets('SportMatch app smoke test', (WidgetTester tester) async {
//     await tester.pumpWidget(
//       MultiProvider(
//         providers: [
//           ChangeNotifierProvider(create: (_) => ThemeProvider()),
//           ChangeNotifierProvider(
//             create: (_) => CurrentUserRoleProvider.forTesting(roleId: 'player'),
//           ),
//         ],
//         child: const MyApp(),
//       ),
//     );

//     expect(find.text('Trang khám phá'), findsOneWidget);
//     expect(find.byIcon(Icons.person_outline), findsOneWidget);
//     expect(find.byIcon(Icons.notifications_none), findsOneWidget);
//     expect(
//       tester.getCenter(find.byIcon(Icons.person_outline)).dx,
//       greaterThan(tester.getCenter(find.byIcon(Icons.notifications_none)).dx),
//     );

//     await tester.tap(find.text('Tìm đối thủ'));
//     await tester.pumpAndSettle();
//     expect(find.text('Trang tìm đối thủ'), findsOneWidget);
//     expect(find.byIcon(Icons.notifications_none), findsOneWidget);

//     await tester.tap(find.text('Lịch sử'));
//     await tester.pumpAndSettle();
//     expect(find.text('Lịch sử trận đấu của tôi'), findsOneWidget);

//     await tester.tap(find.text('Đặt sân'));
//     await tester.pumpAndSettle();
//     expect(find.text('Trang đặt sân'), findsOneWidget);

//     await tester.tap(find.text('Xếp hạng'));
//     await tester.pumpAndSettle();
//     expect(find.text('Bảng xếp hạng'), findsOneWidget);

//     AppGoRouter.router.go(AppRoutes.login);
//     await tester.pumpAndSettle();
//     expect(find.text('Đăng Nhập hoặc Đăng Ký'), findsOneWidget);

//     await tester.tap(find.text('Đăng nhập').last);
//     await tester.pumpAndSettle();
//     expect(find.text('Vui lòng nhập email.'), findsOneWidget);
//     expect(find.text('Vui lòng nhập mật khẩu.'), findsOneWidget);

//     await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
//     await tester.enterText(find.byType(TextFormField).last, 'password');
//     await tester.tap(find.text('Đăng nhập').last);
//     await tester.pumpAndSettle();
//     expect(find.text('Vui lòng nhập email hợp lệ.'), findsOneWidget);

//     AppGoRouter.router.go(AppRoutes.signup);
//     await tester.pumpAndSettle();
//     expect(find.text('Tạo tài khoản bằng email'), findsOneWidget);

//     await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng ký'));
//     await tester.pumpAndSettle();
//     expect(find.text('Vui lòng nhập email.'), findsOneWidget);
//     expect(find.text('Vui lòng nhập mật khẩu.'), findsOneWidget);
//     expect(find.text('Vui lòng xác nhận mật khẩu.'), findsOneWidget);

//     await tester.enterText(
//       find.byKey(const ValueKey('signup-email')),
//       'player@example.com',
//     );
//     await tester.enterText(
//       find.byKey(const ValueKey('signup-password')),
//       'password123',
//     );
//     await tester.enterText(
//       find.byKey(const ValueKey('signup-confirm')),
//       'different123',
//     );
//     await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng ký'));
//     await tester.pumpAndSettle();
//     expect(find.text('Mật khẩu xác nhận không khớp.'), findsOneWidget);
//   });
// }
