import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class UserProfile {
  final String name;
  final String joinedDate;
  final int totalRuns;
  final int totalKm;
  final int zones;
  final double weeklyKm;
  final List<double> weeklyActivity; 
  final int level;
  final double xpProgress;

  const UserProfile({
    required this.name,
    required this.joinedDate,
    required this.totalRuns,
    required this.totalKm,
    required this.zones,
    required this.weeklyKm,
    required this.weeklyActivity,
    this.level = 1,
    this.xpProgress = 0.5,
  });
}

enum ProfileTab { stats, achievements, territories }

class ProfileViewState {
  final ProfileTab activeTab;
  const ProfileViewState({this.activeTab = ProfileTab.stats});
  ProfileViewState copyWith({ProfileTab? activeTab}) =>
      ProfileViewState(activeTab: activeTab ?? this.activeTab);
}


final profileProvider = Provider<UserProfile>((ref) => const UserProfile(
  name: 'Alex Runner',
  joinedDate: 'Joined March 2026',
  totalRuns: 142,
  totalKm: 845,
  zones: 4,
  weeklyKm: 24.5,
  weeklyActivity: [0.4, 0.7, 0.3, 1.0, 0.6, 0.8, 0.5],
  level: 14,
  xpProgress: 0.65,
));

final profileTabProvider =
    StateNotifierProvider<ProfileTabController, ProfileViewState>((ref) {
  return ProfileTabController();
});

class ProfileTabController extends StateNotifier<ProfileViewState> {
  ProfileTabController() : super(const ProfileViewState());
  void setTab(ProfileTab tab) => state = state.copyWith(activeTab: tab);
}


class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final tabState = ref.watch(profileTabProvider);
    final tabController = ref.read(profileTabProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF09090B) : const Color(0xFFF4F4F5);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: Text(
          'Profile',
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
                Icons.settings_outlined,
                color: isDark ? Colors.white : const Color(0xFF18181B),
              ),
              onPressed: () => context.push('/settings'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          children: [
            // Avatar
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF10B981), width: 3),
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, size: 48, color: Color(0xFF71717A)),
                  ),
                ),
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      border: Border.all(color: isDark ? const Color(0xFF09090B) : const Color(0xFFF4F4F5), width: 2),
                    ),
                    child: const Icon(Icons.edit, size: 14, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Name & joined
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  profile.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    color: isDark ? Colors.white : const Color(0xFF18181B),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'LVL ${profile.level}',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              profile.joinedDate,
              style: const TextStyle(fontSize: 14, color: Color(0xFF71717A)),
            ),
            const SizedBox(height: 16),
            
            // XP Progress Bar matching demo
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'XP PROGRESS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: isDark ? const Color(0xFF71717A) : const Color(0xFF52525B),
                      ),
                    ),
                    Text(
                      '${(profile.xpProgress * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: profile.xpProgress,
                    minHeight: 6,
                    backgroundColor: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Tab toggle
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF27272A) : Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: ProfileTab.values.map((tab) {
                  final labels = ['Stats', 'Achievements', 'Territories'];
                  final selected = tabState.activeTab == tab;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => tabController.setTab(tab),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFF10B981) : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          labels[tab.index],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: selected ? Colors.white : const Color(0xFF71717A),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            if (tabState.activeTab == ProfileTab.stats) ...[
              // 3 stat boxes
              Row(
                children: [
                  _StatBox(
                    icon: Icons.show_chart,
                    value: '${profile.totalRuns}',
                    label: 'RUNS',
                    isDark: isDark,
                  ),
                  const SizedBox(width: 12),
                  _StatBox(
                    icon: Icons.location_on_outlined,
                    value: '${profile.totalKm}',
                    label: 'KM',
                    isDark: isDark,
                  ),
                  const SizedBox(width: 12),
                  _StatBox(
                    icon: Icons.outlined_flag,
                    value: '${profile.zones}',
                    label: 'ZONES',
                    isDark: isDark,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Weekly Activity card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF27272A) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Weekly Activity',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: isDark ? Colors.white : const Color(0xFF18181B),
                          ),
                        ),
                        Text(
                          '${profile.weeklyKm} km',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _WeeklyChart(values: profile.weeklyActivity, isDark: isDark),
                  ],
                ),
              ),
            ] else if (tabState.activeTab == ProfileTab.achievements) ...[
              _PlaceholderTab(label: 'Achievements coming soon', isDark: isDark),
            ] else ...[
              _PlaceholderTab(label: 'Territory history coming soon', isDark: isDark),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool isDark;

  const _StatBox({
    required this.icon,
    required this.value,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF27272A) : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: const Color(0xFF10B981)),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF18181B),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                color: Color(0xFF71717A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  final List<double> values;
  final bool isDark;
  const _WeeklyChart({required this.values, required this.isDark});

  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return SizedBox(
      height: 80,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(values.length, (i) {
          final isToday = i == 3; // Wednesday is highlighted as highest
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Container(
                  width: 28,
                  height: 60 * values[i],
                  decoration: BoxDecoration(
                    color: isToday
                        ? const Color(0xFF10B981)
                        : (isDark
                            ? const Color(0xFF3F3F46)
                            : const Color(0xFFE4E4E7)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                days[i],
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isDark ? const Color(0xFF71717A) : const Color(0xFF52525B),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String label;
  final bool isDark;
  const _PlaceholderTab({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF27272A) : Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(color: Color(0xFF71717A)),
        ),
      ),
    );
  }
}
