// LAGONA Shareholder App Test
//
// This is a basic Flutter widget test for the LAGONA Shareholder app.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lagona_shareholder_app/main.dart';

void main() {
  testWidgets('LAGONA Shareholder app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LagonaShareholderApp());

    // Wait for splash screen animation
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Verify that the app shows the LAGONA branding
    expect(find.text('LAGONA'), findsOneWidget);
  });

  testWidgets('App navigation smoke test', (WidgetTester tester) async {
    // Build our app
    await tester.pumpWidget(
      const ProviderScope(
        child: LagonaShareholderApp(),
      ),
    );

    // Wait for animations
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Check if we can find key UI elements
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}