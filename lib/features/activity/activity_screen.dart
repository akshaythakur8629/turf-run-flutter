import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

// ── Model ─────────────────────────────────────────────────────────────────────

class ActivityItem {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String time;

  const ActivityItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.time,
  });
}

// ── Controller ────────────────────────────────────────────────────────────────

final activityProvider = Provider<List<ActivityItem>>((ref) => [
  const ActivityItem(
    icon: Icons.shield_outlined,
    iconColor: Color(0xFFEF4444),
    title: 'Territory Lost!',
    subtitle: 'Alex M. just stole "River Path North" from you.',
    time: '2 hours ago',
  ),
  const ActivityItem(
    icon: Icons.emoji_events_outlined,
    iconColor: Color(0xFFEAB308),
    title: 'Rank Up!',
    subtitle: 'You are now #1 on "Park Loop".',
    time: '5 hours ago',
  ),
  const ActivityItem(
    icon: Icons.outlined_flag,
    iconColor: Color(0xFF10B981),
    title: 'New Territory Unlocked',
    subtitle: 'You successfully claimed "Downtown Loop".',
    time: '1 day ago',
  ),
  const ActivityItem(
    icon: Icons.location_on_outlined,
    iconColor: Color(0xFF71717A),
    title: 'Run Completed',
    subtitle: 'You ran 5.24 km in 28:14.',
    time: '1 day ago',
  ),
]);

// ── View ──────────────────────────────────────────────────────────────────────

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(activityProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09090B) : const Color(0xFFF4F4F5),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF09090B) : const Color(0xFFF4F4F5),
        elevation: 0,
        title: Text(
          'Activity',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 28,
            color: isDark ? Colors.white : const Color(0xFF18181B),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF27272A) : Colors.white,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                Icons.notifications_outlined,
                color: isDark ? Colors.white : const Color(0xFF18181B),
              ),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, i) => _ActivityCard(item: items[i], isDark: isDark),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final ActivityItem item;
  final bool isDark;
  const _ActivityCard({required this.item, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF27272A) : Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: item.iconColor.withAlpha(30),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(item.icon, color: item.iconColor, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: isDark ? Colors.white : const Color(0xFF18181B),
                        ),
                      ),
                    ),
                    Text(
                      item.time,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF71717A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF71717A),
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
