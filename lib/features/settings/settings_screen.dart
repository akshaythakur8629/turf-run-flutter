import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../core/providers/theme_provider.dart';
import '../../shared/widgets/neon_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSettingsSection(
            context,
            title: 'Appearance',
            children: [
              _buildToggleTile(
                context,
                label: 'Dark Mode',
                value: themeMode == ThemeMode.dark,
                onChanged: (value) {
                  final newMode = value ? ThemeMode.dark : ThemeMode.light;
                  ref.read(themeProvider.notifier).setThemeMode(newMode);
                },
                icon: Icons.dark_mode_outlined,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSettingsSection(
            context,
            title: 'Preferences',
            children: [
              _buildToggleTile(
                context,
                label: 'Metric Units (km)',
                value: true,
                onChanged: (value) {},
                icon: Icons.square_foot_outlined,
              ),
              _buildToggleTile(
                context,
                label: 'Push Notifications',
                value: true,
                onChanged: (value) {},
                icon: Icons.notifications_none_outlined,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSettingsSection(
            context,
            title: 'Account',
            children: [
              _buildLinkTile(
                context,
                label: 'Edit Profile',
                onTap: () {},
                icon: Icons.person_outline,
              ),
              _buildLinkTile(
                context,
                label: 'Privacy Policy',
                onTap: () {},
                icon: Icons.privacy_tip_outlined,
              ),
              _buildLinkTile(
                context,
                label: 'Log Out',
                onTap: () {},
                icon: Icons.logout,
                isDangerous: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, {required String title, required List<Widget> children}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 12),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ),
        TurfCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildToggleTile(
    BuildContext context, {
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.onSurfaceVariant, size: 22),
      title: Text(label, style: theme.textTheme.bodyLarge),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeThumbColor: theme.colorScheme.primary,
        activeTrackColor: theme.colorScheme.primary.withAlpha(50),
      ),
    );
  }

  Widget _buildLinkTile(
    BuildContext context, {
    required String label,
    required VoidCallback onTap,
    required IconData icon,
    bool isDangerous = false,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(
        icon, 
        color: isDangerous ? Colors.red : theme.colorScheme.onSurfaceVariant,
        size: 22,
      ),
      title: Text(
        label, 
        style: theme.textTheme.bodyLarge?.copyWith(
          color: isDangerous ? Colors.red : theme.colorScheme.onSurface,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant, size: 20),
      onTap: onTap,
    );
  }
}
