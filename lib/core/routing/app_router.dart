import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../features/home/main_navigation_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/home/run_summary_screen.dart';
import '../../features/home/run_active_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/onboarding/location_permission_screen.dart';
import '../providers/auth_provider.dart';
import '../providers/onboarding_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  final onboardingState = ref.watch(onboardingProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: _RouterRefreshNotifier(ref),
    redirect: (context, state) {
      final isLoggingIn = state.matchedLocation == '/login';
      final isSigningUp = state.matchedLocation == '/signup';
      final isOnboarding = state.matchedLocation == '/onboarding';

      // 1. If onboarding is not completed, force onboarding screen
      if (!onboardingState) {
        return isOnboarding ? null : '/onboarding';
      }

      // 2. If onboarding is complete but not authenticated, force login
      if (!authState) {
        if (isLoggingIn || isSigningUp) return null;
        return '/login';
      }

      // 3. If authenticated but on auth screens, go to home
      if (authState && (isLoggingIn || isSigningUp || isOnboarding)) {
        return '/';
      }

      // Otherwise, stay where you are
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const MainNavigationScreen(),
      ),
      GoRoute(
        path: '/run/active',
        builder: (context, state) => const RunActiveScreen(),
      ),
      GoRoute(
        path: '/run-summary',
        builder: (context, state) => const RunSummaryScreen(),
      ),
      GoRoute(
        path: '/location-permission',
        builder: (context, state) => const LocationPermissionScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(authProvider, (previous, next) => notifyListeners());
    ref.listen(onboardingProvider, (previous, next) => notifyListeners());
  }
}
