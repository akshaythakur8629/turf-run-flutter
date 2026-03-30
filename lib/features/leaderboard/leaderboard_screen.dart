import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

// ── Model ─────────────────────────────────────────────────────────────────────

class LeaderboardEntry {
  final int rank;
  final String name;
  final int points;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.points,
    this.isCurrentUser = false,
  });
}

enum LeaderboardTab { topRunners, mostTerritories, fastestRunners }

class LeaderboardState {
  final LeaderboardTab activeTab;
  const LeaderboardState({this.activeTab = LeaderboardTab.topRunners});
  LeaderboardState copyWith({LeaderboardTab? activeTab}) =>
      LeaderboardState(activeTab: activeTab ?? this.activeTab);
}

// ── Controller ────────────────────────────────────────────────────────────────

class LeaderboardController extends StateNotifier<LeaderboardState> {
  LeaderboardController() : super(const LeaderboardState());

  void setTab(LeaderboardTab tab) => state = state.copyWith(activeTab: tab);

  List<LeaderboardEntry> getEntries() => const [
    LeaderboardEntry(rank: 1, name: 'Alex M.', points: 12450),
    LeaderboardEntry(rank: 2, name: 'Sarah J.', points: 11200),
    LeaderboardEntry(rank: 3, name: 'You', points: 10850, isCurrentUser: true),
    LeaderboardEntry(rank: 4, name: 'Mike T.', points: 9400),
    LeaderboardEntry(rank: 5, name: 'Emma W.', points: 8900),
  ];
}

final leaderboardProvider =
    StateNotifierProvider<LeaderboardController, LeaderboardState>((ref) {
  return LeaderboardController();
});

// ── View ──────────────────────────────────────────────────────────────────────

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(leaderboardProvider);
    final controller = ref.read(leaderboardProvider.notifier);
    final entries = controller.getEntries();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF09090B) : const Color(0xFFF4F4F5);
    final cardBg = isDark ? const Color(0xFF27272A) : Colors.white;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: Text(
          'Leaderboard',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 28,
            color: isDark ? Colors.white : const Color(0xFF18181B),
          ),
        ),
      ),
      body: Column(
        children: [
          // Segmented tab bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  _TabChip(
                    icon: Icons.emoji_events_outlined,
                    label: 'TOP RUNNERS',
                    selected: state.activeTab == LeaderboardTab.topRunners,
                    onTap: () => controller.setTab(LeaderboardTab.topRunners),
                  ),
                  _TabChip(
                    icon: Icons.outlined_flag,
                    label: 'MOST TERRITORIES',
                    selected: state.activeTab == LeaderboardTab.mostTerritories,
                    onTap: () => controller.setTab(LeaderboardTab.mostTerritories),
                  ),
                  _TabChip(
                    icon: Icons.flash_on,
                    label: 'FASTEST RUNNERS',
                    selected: state.activeTab == LeaderboardTab.fastestRunners,
                    onTap: () => controller.setTab(LeaderboardTab.fastestRunners),
                  ),
                ],
              ),
            ),
          ),

          // Leaderboard list
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: entries.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, i) =>
                  _EntryCard(entry: entries[i], isDark: isDark),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF10B981) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: selected ? Colors.white : const Color(0xFF71717A)),
              const SizedBox(height: 3),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: selected ? Colors.white : const Color(0xFF71717A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final LeaderboardEntry entry;
  final bool isDark;

  const _EntryCard({required this.entry, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF27272A) : Colors.white;
    final greenTint = const Color(0xFF10B981).withAlpha(20);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: entry.isCurrentUser ? greenTint : cardBg,
        borderRadius: BorderRadius.circular(24),
        border: entry.isCurrentUser
            ? Border.all(color: const Color(0xFF10B981), width: 1.5)
            : null,
      ),
      child: Row(
        children: [
          // Rank / Medal
          SizedBox(
            width: 36,
            child: _rankWidget(entry.rank),
          ),
          const SizedBox(width: 8),

          // Avatar
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF3F3F46) : const Color(0xFFE4E4E7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: Color(0xFF71717A), size: 22),
              ),
              if (entry.isCurrentUser)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),

          // Name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: entry.isCurrentUser
                        ? const Color(0xFF10B981)
                        : (isDark ? Colors.white : const Color(0xFF18181B)),
                  ),
                ),
                if (entry.isCurrentUser)
                  const Text(
                    'YOU',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: Color(0xFF10B981),
                    ),
                  ),
              ],
            ),
          ),

          // Points
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatPoints(entry.points),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: isDark ? Colors.white : const Color(0xFF18181B),
                ),
              ),
              const Text(
                'PTS',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF71717A),
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rankWidget(int rank) {
    if (rank == 1) {
      return const _MedalIcon(color: Color(0xFFEAB308));
    } else if (rank == 2) {
      return const _MedalIcon(color: Color(0xFF9CA3AF));
    } else if (rank == 3) {
      return const _MedalIcon(color: Color(0xFFD97706));
    } else {
      return Text(
        '#$rank',
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
          color: Color(0xFF71717A),
        ),
      );
    }
  }

  String _formatPoints(int pts) {
    if (pts >= 1000) {
      final k = pts ~/ 1000;
      final rem = (pts % 1000).toString().padLeft(3, '0');
      return '$k,$rem';
    }
    return pts.toString();
  }
}

class _MedalIcon extends StatelessWidget {
  final Color color;
  const _MedalIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.military_tech, color: color, size: 28);
  }
}
