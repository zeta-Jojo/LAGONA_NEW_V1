// LAGONA Express App Test
//
// This is a basic Flutter widget test for the LAGONA Express delivery platform.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lagona_app/main.dart';

void main() {
  testWidgets('LAGONA Express app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LagonaExpressApp());

    // Wait for splash screen animation
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Verify that the app shows the LAGONA branding
    expect(find.text('LAGONA'), findsOneWidget);
    expect(find.text('EXPRESS'), findsOneWidget);
  });

  testWidgets('App navigation smoke test', (WidgetTester tester) async {
    // Build our app
    await tester.pumpWidget(
      const ProviderScope(
        child: LagonaExpressApp(),
      ),
    );

    // Wait for animations
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Check if we can find key UI elements
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
