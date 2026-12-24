// Test de base pour l'application ANONYM
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:anonym_mobile/main.dart';

void main() {
  testWidgets('ANONYM app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AnonymApp());

    // Verify that the app builds without errors
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
