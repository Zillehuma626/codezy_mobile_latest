import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:codezy_mobile/main.dart';

void main() {
  testWidgets('Codezy app loads login screen', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const CodezyApp());

    // Verify Login screen content
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2)); // Email + Password
    expect(find.text('Login'), findsOneWidget);
  });
}
