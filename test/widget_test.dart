// This is a basic Flutter widget test for Indoor Navigator App.

import 'package:flutter_test/flutter_test.dart';

import 'package:indoor_navigation_app/main.dart';

void main() {
  testWidgets('Indoor Navigator app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const IndoorNavigatorApp());

    // Wait for initialization
    await tester.pumpAndSettle();

    // Verify that the home screen loads with Select Building button
    expect(find.text('SELECT BUILDING'), findsOneWidget);
    expect(find.text('Indoor Navigator'), findsOneWidget);
  });
}
