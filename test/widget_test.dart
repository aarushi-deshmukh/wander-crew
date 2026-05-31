// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_crew/main.dart';
import 'package:wander_crew/core/config/app_router.dart';
import 'package:wander_crew/features/auth/screens/onboarding_screen.dart';

void main() {
  testWidgets('Onboarding screen smoke test', (WidgetTester tester) async {
    final mockRouter = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, __) => const OnboardingScreen(),
        ),
      ],
    );

    // Build our app under ProviderScope and override the router
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          routerProvider.overrideWithValue(mockRouter),
        ],
        child: const WanderCrewApp(),
      ),
    );

    // Verify that onboarding starts at first slide
    expect(find.text('Plan Together'), findsOneWidget);
    expect(find.text('Share Memories'), findsNothing);

    // Allow animations to finish and clean up pending timers
    await tester.pumpAndSettle();
  });
}
