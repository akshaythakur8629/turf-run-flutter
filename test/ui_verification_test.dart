import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turfrun/app.dart';
import 'package:turfrun/core/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('UI Verification: Onboarding -> Login -> Signup Flow', (WidgetTester tester) async {
    // 1. Initial Launch: Onboarding Splash
    await tester.pumpWidget(
      const ProviderScope(
        child: TurfrunApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Splash Screen
    expect(find.text('TurfRun'), findsOneWidget);
    expect(find.text('OWN YOUR STREETS'), findsOneWidget);
    
    // Check color (Emerald Neon)
    final mapIcon = tester.widget<Icon>(find.byIcon(Icons.map));
    expect(mapIcon.color, AppTheme.primaryEmeraldLight);
    expect(mapIcon.color, const Color(0xFF10B981));

    // 2. Next Page: Run Your Routes
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Run Your Routes'), findsOneWidget);
    expect(find.text('Track your runs and exploreYour city'), findsOneWidget);
    expect(find.byIcon(Icons.location_on), findsOneWidget);

    // 3. Next Page: Claim Territories
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Claim Territories'), findsOneWidget);
    expect(find.byIcon(Icons.flag_outlined), findsOneWidget);

    // 4. Next Page: Compete With Runners
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Compete With Runners'), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events_outlined), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // 5. Navigate to Login
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    
    // Verify Login Screen
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in to defend your territories.'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);
    expect(find.text('Continue with Email'), findsOneWidget);

    // 6. Navigate to Signup
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    
    // Verify Signup Screen
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Join the battle for your streets.'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    
    // Verify Sign Up button color
    final signUpButton = tester.widget<ElevatedButton>(find.ancestor(
      of: find.text('Sign Up'),
      matching: find.byType(ElevatedButton),
    ));
    expect(signUpButton.style?.backgroundColor?.resolve({}), AppTheme.primaryEmeraldLight);
  });
}
