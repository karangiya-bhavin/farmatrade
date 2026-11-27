import 'package:farmatrade/screens/onboarding_screen/onboarding_1.dart';
import 'package:farmatrade/screens/splash_screen/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'SplashScreen displays elements and redirects to Onboarding1 after 3 seconds',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(),
      ),
    );

    // Verify initial splash screen content
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Buy fresh. Sell smart.'), findsOneWidget);
    expect(find.byType(Onboarding1), findsNothing);

    // Advance time by 2 seconds (less than 3 seconds)
    await tester.pump(const Duration(seconds: 2));

    // Still on SplashScreen
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(Onboarding1), findsNothing);

    // Advance remaining 1 second (total 3 seconds reached)
    await tester.pump(const Duration(seconds: 1));

    // Allow transition animation to settle
    await tester.pumpAndSettle();

    // Verify redirection to Onboarding1
    expect(find.byType(Onboarding1), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });
}
