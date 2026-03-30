import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

// ── Model ─────────────────────────────────────────────────────────────────────

enum TerritoryStatus { secure, challenged, lost }

class TerritoryModel {
  final String name;
  final double distanceKm;
  final TerritoryStatus status;
  final int totalRuns;
  final String lastDefended;

  const TerritoryModel({
    required this.name,
    required this.distanceKm,
    required this.status,
    required this.totalRuns,
    required this.lastDefended,
  });
}

// ── Controller ────────────────────────────────────────────────────────────────

final territoriesProvider = Provider<List<TerritoryModel>>((ref) => const [
  TerritoryModel(
    name: 'Downtown Loop',
    distanceKm: 5.24,
    status: TerritoryStatus.secure,
    totalRuns: 12,
    lastDefended: '2 days ago',
  ),
  TerritoryModel(
    name: 'River Path North',
    distanceKm: 8.10,
    status: TerritoryStatus.challenged,
    totalRuns: 8,
    lastDefended: '5 hours ago',
  ),
  TerritoryModel(
    name: 'City Park 5K',
    distanceKm: 5.00,
    status: TerritoryStatus.secure,
    totalRuns: 15,
    lastDefended: '1 week ago',
  ),
  TerritoryModel(
    name: 'Tech District',
    distanceKm: 3.20,
    status: TerritoryStatus.lost,
    totalRuns: 3,
    lastDefended: '2 weeks ago',
  ),
]);

// ── View ──────────────────────────────────────────────────────────────────────

class TerritoriesScreen extends ConsumerWidget {
  const TerritoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final territories = ref.watch(territoriesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF09090B) : const Color(0xFFF4F4F5);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your Turf',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 28,
                      color: isDark ? Colors.white : const Color(0xFF18181B),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withAlpha(30),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: const Color(0xFF10B981).withAlpha(80)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.outlined_flag, color: Color(0xFF10B981), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${territories.length} Zones',
                          style: const TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Text(
                'Defend your territories to keep them.',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? const Color(0xFF71717A) : const Color(0xFF52525B),
                ),
              ),
            ),

            // Territory list
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: territories.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, i) =>
                    _TerritoryCard(territory: territories[i], isDark: isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TerritoryCard extends StatelessWidget {
  final TerritoryModel territory;
  final bool isDark;

  const _TerritoryCard({required this.territory, required this.isDark});

  Color get _accentColor {
    switch (territory.status) {
      case TerritoryStatus.secure:
        return const Color(0xFF10B981);
      case TerritoryStatus.challenged:
        return const Color(0xFFEAB308);
      case TerritoryStatus.lost:
        return const Color(0xFFEF4444);
    }
  }

  String get _statusLabel {
    switch (territory.status) {
      case TerritoryStatus.secure:
        return 'SECURE';
      case TerritoryStatus.challenged:
        return 'CHALLENGED';
      case TerritoryStatus.lost:
        return 'LOST';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF27272A) : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.hardEdge,
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left accent bar
            Container(width: 5, color: _accentColor),

            // Card content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          territory.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: isDark ? Colors.white : const Color(0xFF18181B),
                          ),
                        ),
                        // Status chip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _accentColor.withAlpha(25),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: _accentColor.withAlpha(60)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.shield_outlined, size: 12, color: _accentColor),
                              const SizedBox(width: 4),
                              Text(
                                _statusLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                  color: _accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: Color(0xFF71717A)),
                        const SizedBox(width: 4),
                        Text(
                          '${territory.distanceKm.toStringAsFixed(2)} km',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF71717A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TOTAL RUNS',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                  color: Color(0xFF71717A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${territory.totalRuns}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : const Color(0xFF18181B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'LAST DEFENDED',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                  color: Color(0xFF71717A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                territory.lastDefended,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : const Color(0xFF18181B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            color: Color(0xFF71717A), size: 22),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
