// This is a basic Flutter widget test for SportMatch.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sportmatch/app.dart';
import 'package:sportmatch/core/provider/theme_provider.dart';

void main() {
  testWidgets('SportMatch app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => ThemeProvider(),
          ),
        ],
        child: const MyApp(),
      ),
    );

    // Verify that the welcome text is displayed.
    expect(find.text('Chào mừng đến với SportMatch!'), findsOneWidget);
  });
}
