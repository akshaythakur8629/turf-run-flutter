import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../core/providers/onboarding_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../shared/widgets/neon_widgets.dart';

class OnboardingScreen extends HookConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageController = usePageController();
    final currentPage = useState(0);
    final theme = Theme.of(context);
    
    final onboardingData = [
      {
        'title': 'TurfRun',
        'subtitle': 'OWN YOUR STREETS',
        'icon': Icons.map, // Map icon for splash
        'color': theme.colorScheme.primary,
        'isSplash': true,
      },
      {
        'title': 'Run Your Routes',
        'subtitle': 'Track your runs and exploreYour city',
        'icon': Icons.location_on, // Exact icon from screenshot
        'color': theme.colorScheme.primary,
      },
      {
        'title': 'Claim Territories',
        'subtitle': 'Repeat routes to own them',
        'icon': Icons.flag_outlined, // Exact icon from screenshot
        'color': theme.colorScheme.primary,
      },
      {
        'title': 'Compete With Runners',
        'subtitle': 'Defend your routes and steal others',
        'icon': Icons.emoji_events_outlined, // Exact icon from screenshot
        'color': theme.colorScheme.primary,
        'isLast': true,
      },
    ];

    useEffect(() {
      final timer = Timer.periodic(const Duration(seconds: 2), (timer) {
        if (currentPage.value < onboardingData.length - 1) {
          pageController.nextPage(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else {
          timer.cancel();
        }
      });
      return timer.cancel;
    }, [pageController]);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background Grid Effect (Subtle)
          Positioned.fill(
            child: CustomPaint(
              painter: GridPainter(
                color: Theme.of(context).colorScheme.onSurface.withAlpha(8),
              ),
            ),
          ),
          PageView.builder(
            controller: pageController,
            onPageChanged: (index) => currentPage.value = index,
            itemCount: onboardingData.length,
            itemBuilder: (context, index) {
              final data = onboardingData[index];
              return OnboardingPage(
                data: data,
                isLast: index == onboardingData.length - 1,
              );
            },
          ),
          // Theme Toggle
          Positioned(
            top: 50,
            right: 20,
            child: IconButton(
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
                color: Theme.of(context).colorScheme.primary,
              ),
              onPressed: () {
                final currentMode = ref.read(themeProvider);
                ref.read(themeProvider.notifier).setThemeMode(
                      currentMode == ThemeMode.dark
                          ? ThemeMode.light
                          : ThemeMode.dark,
                    );
              },
            ),
          ),
          // Indicator and Button
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    onboardingData.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: currentPage.value == index ? 24 : 8,
                      decoration: BoxDecoration(
                        color: currentPage.value == index
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withAlpha(128),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: NeonButton(
                    onPressed: () async {
                      if (currentPage.value == onboardingData.length - 1) {
                        await ref.read(onboardingProvider.notifier).completeOnboarding();
                        if (context.mounted) context.go('/');
                      } else {
                        pageController.nextPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    label: currentPage.value == onboardingData.length - 1
                        ? 'Get Started'
                        : 'Next',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isLast;

  const OnboardingPage({
    super.key,
    required this.data,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSplash = data['isSplash'] ?? false;
    final color = data['color'] as Color;

    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon with Glow
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                // Outer Neon Glow (Subtle)
                BoxShadow(
                  color: color.withAlpha(30),
                  blurRadius: 40,
                  spreadRadius: 1,
                ),
                // Inner shining edge
                BoxShadow(
                  color: color.withAlpha(80),
                  blurRadius: 4,
                  spreadRadius: -2,
                  offset: const Offset(1, 1),
                ),
              ],
            ),
            child: Icon(
              data['icon'] as IconData,
              size: 100,
              color: color,
            ),
          ),
          const SizedBox(height: 60),
          Text(
            data['title'] as String,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            data['subtitle'] as String,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(179),
              fontSize: 18,
              letterSpacing: isSplash ? 2.0 : 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  final Color color;

  GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    const spacing = 30.0;
    for (var i = 0.0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (var i = 0.0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
