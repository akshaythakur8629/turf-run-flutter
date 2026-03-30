import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/run_provider.dart';

/// Full-screen Active Run view.
/// Layout: dark map (top ~57%) + white stats panel (bottom ~43%).
class RunActiveScreen extends ConsumerWidget {
  const RunActiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final run = ref.watch(runProvider);
    final controller = ref.read(runProvider.notifier);

    final isRecording = run.status == RunStatus.recording;
    final center = run.currentLocation ?? const LatLng(37.7749, -122.4194);

    return Scaffold(
      backgroundColor: const Color(0xFF18181B),
      body: Column(
        children: [
          // ── Top: Dark Map ──────────────────────────────────────────────────
          Expanded(
            flex: 57,
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: 16,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none, // locked during run
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                      subdomains: const ['a', 'b', 'c', 'd'],
                      userAgentPackageName: 'com.example.turfrun',
                    ),
                    // Route polyline
                    if (run.routePoints.length >= 2)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: run.routePoints,
                            strokeWidth: 4,
                            color: const Color(0xFF10B981),
                          ),
                        ],
                      ),
                    // Current location dot
                    if (run.currentLocation != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: run.currentLocation!,
                            width: 20,
                            height: 20,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF10B981).withAlpha(120),
                                    blurRadius: 10,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                // RECORDING / PAUSED badge
                Positioned(
                  top: MediaQuery.of(context).padding.top + 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _StatusBadge(isRecording: isRecording),
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom: White Stats Panel ──────────────────────────────────────
          Expanded(
            flex: 43,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Distance
                    Column(
                      children: [
                        const Text(
                          'DISTANCE',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2,
                            color: Color(0xFF71717A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: run.distance.toStringAsFixed(2),
                                style: const TextStyle(
                                  fontSize: 64,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF18181B),
                                  letterSpacing: -2,
                                ),
                              ),
                              const TextSpan(
                                text: ' km',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF71717A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // TIME | PACE | CALORIES row
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _StatCell(label: 'TIME', value: run.formattedTime),
                          _Divider(),
                          _StatCell(label: 'PACE', value: run.formattedPace),
                          _Divider(),
                          _StatCell(label: 'CALORIES', value: '${run.calories}'),
                        ],
                      ),
                    ),

                    // Control buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Pause / Resume button
                        _CircleButton(
                          onTap: () {
                            if (isRecording) {
                              controller.pauseRun();
                            } else {
                              controller.resumeRun();
                            }
                          },
                          backgroundColor: isRecording
                              ? const Color(0xFFF4F4F5)
                              : const Color(0xFF10B981),
                          child: Icon(
                            isRecording ? Icons.pause : Icons.play_arrow,
                            size: 32,
                            color: isRecording
                                ? const Color(0xFF18181B)
                                : Colors.white,
                          ),
                        ),
                        const SizedBox(width: 24),
                        // Stop button
                        _CircleButton(
                          onTap: () {
                            controller.stopRun();
                            context.go('/run-summary');
                          },
                          backgroundColor: const Color(0xFFEF4444),
                          child: const Icon(
                            Icons.stop,
                            size: 32,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final bool isRecording;
  const _StatusBadge({required this.isRecording});

  @override
  Widget build(BuildContext context) {
    final color = isRecording ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final label = isRecording ? 'RECORDING' : 'PAUSED';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        border: Border.all(color: color.withAlpha(80)),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  const _StatCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: Color(0xFF71717A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFF18181B),
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: const Color(0xFFE4E4E7));
  }
}

class _CircleButton extends StatelessWidget {
  final VoidCallback onTap;
  final Color backgroundColor;
  final Widget child;

  const _CircleButton({
    required this.onTap,
    required this.backgroundColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: backgroundColor.withAlpha(80),
              blurRadius: 16,
              spreadRadius: 2,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
