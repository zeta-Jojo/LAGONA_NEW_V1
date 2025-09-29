// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lagona_business_hub_app/main.dart';

void main() {
  testWidgets('LAGONA Business Hub App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: LagonaBusinessHubApp()));

    // Verify that the app loads with LAGONA branding
    expect(find.text('LAGONA'), findsOneWidget);
    expect(find.text('Initializing...'), findsOneWidget);

    // Wait for splash screen to complete
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Should navigate to onboarding screen
    expect(find.text('Welcome to LAGONA'), findsOneWidget);
  });
}
