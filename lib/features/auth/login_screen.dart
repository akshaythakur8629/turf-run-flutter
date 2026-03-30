import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../core/providers/auth_provider.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              // Logo and Brand Name
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.map,
                      color: Colors.black,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'TurfRun',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 60),
              Text(
                'Welcome back',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Sign in to defend your territories.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 60),
              // SSO Buttons
              _buildSSOButton(
                context,
                label: 'Continue with Google',
                logoProvider: 'google',
                onPressed: () => ref.read(authProvider.notifier).login(),
              ),
              const SizedBox(height: 16),
              _buildSSOButton(
                context,
                label: 'Continue with Apple',
                logoProvider: 'apple',
                onPressed: () => ref.read(authProvider.notifier).login(),
              ),
              const SizedBox(height: 32),
              // OR Divider
              Row(
                children: [
                  Expanded(child: Divider(color: theme.colorScheme.outline)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'or',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: theme.colorScheme.outline)),
                ],
              ),
              const SizedBox(height: 32),
              // Email Button
              _buildSSOButton(
                context,
                label: 'Continue with Email',
                logoProvider: 'email',
                onPressed: () {},
                isOutline: true,
              ),
              const SizedBox(height: 80),
              // Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/signup'),
                    child: Text(
                      'Sign up',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSSOButton(
    BuildContext context, {
    required String label,
    required String logoProvider,
    required VoidCallback onPressed,
    bool isOutline = false,
  }) {
    final theme = Theme.of(context);
    // Exact colors from screenshots
    final backgroundColor = isOutline 
        ? Colors.transparent 
        : (logoProvider == 'google' 
            ? const Color(0xFFF3F4F6) // light gray for google
            : const Color(0xFF18181B)); // dark zinc for apple/email
            
    final foregroundColor = isOutline
        ? theme.colorScheme.onSurface
        : (logoProvider == 'google' ? Colors.black : Colors.white);

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          side: isOutline 
              ? BorderSide(color: theme.colorScheme.outline, width: 1)
              : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (logoProvider == 'google') ...[
              // Modern Google G
              Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: Center(
                  child: Image.network(
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/1200px-Google_%22G%22_logo.svg.png',
                    height: 18,
                    errorBuilder: (context, error, stackTrace) => const Text('G', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ),
              ),
            ] else if (logoProvider == 'apple') ...[
              Icon(Icons.apple, color: foregroundColor, size: 24),
            ] else if (logoProvider == 'email') ...[
              Icon(Icons.email_outlined, color: foregroundColor, size: 20),
            ],
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
