import 'package:farmatrade/screens/login_screen/login_screen.dart';
import 'package:farmatrade/screens/onboarding_screen/onboarding_1.dart';
import 'package:farmatrade/screens/onboarding_screen/onboarding_2.dart';
import 'package:farmatrade/screens/onboarding_screen/onboarding_3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'Sequential forward navigation (1 -> 2 -> 3 -> Login) and full back navigation (Login -> 3 -> 2 -> 1)',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Onboarding1(),
      ),
    );

    // Initial check: on Onboarding1
    expect(find.byType(Onboarding1), findsOneWidget);
    expect(find.byType(Onboarding2), findsNothing);
    expect(find.byType(Onboarding3), findsNothing);
    expect(find.byType(LoginScreen), findsNothing);

    // Tap 'Next' on Onboarding1 -> goes to Onboarding2
    await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
    await tester.pumpAndSettle();

    expect(find.byType(Onboarding2), findsOneWidget);
    expect(find.byType(Onboarding1), findsNothing);

    // Tap 'Next' on Onboarding2 -> goes to Onboarding3
    await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
    await tester.pumpAndSettle();

    expect(find.byType(Onboarding3), findsOneWidget);
    expect(find.byType(Onboarding2), findsNothing);

    // Tap 'Next' on Onboarding3 -> goes to LoginScreen
    await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(Onboarding3), findsNothing);

    // BACK ACTION 1: Back from LoginScreen MUST go to Onboarding3
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();

    expect(find.byType(Onboarding3), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(Onboarding2), findsNothing);

    // BACK ACTION 2: Back from Onboarding3 MUST go to Onboarding2
    navigator.pop();
    await tester.pumpAndSettle();

    expect(find.byType(Onboarding2), findsOneWidget);
    expect(find.byType(Onboarding3), findsNothing);

    // BACK ACTION 3: Back from Onboarding2 MUST go to Onboarding1
    navigator.pop();
    await tester.pumpAndSettle();

    expect(find.byType(Onboarding1), findsOneWidget);
    expect(find.byType(Onboarding2), findsNothing);
  });

  testWidgets('Onboarding1 Skip button navigates to LoginScreen and pops back to Onboarding1',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Onboarding1(),
      ),
    );

    expect(find.byType(Onboarding1), findsOneWidget);

    // Tap Skip
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(Onboarding1), findsNothing);

    // Back from Login goes back to Onboarding1
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();

    expect(find.byType(Onboarding1), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('Onboarding2 Skip button navigates to LoginScreen and pops back to Onboarding2',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Onboarding2(),
      ),
    );

    expect(find.byType(Onboarding2), findsOneWidget);

    // Tap Skip
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(Onboarding2), findsNothing);

    // Back from Login goes back to Onboarding2
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();

    expect(find.byType(Onboarding2), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('Onboarding3 Skip button navigates to LoginScreen and pops back to Onboarding3',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Onboarding3(),
      ),
    );

    expect(find.byType(Onboarding3), findsOneWidget);

    // Tap Skip
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(Onboarding3), findsNothing);

    // Back from Login goes back to Onboarding3
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();

    expect(find.byType(Onboarding3), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });
}
