import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/providers/run_provider.dart';
import '../../shared/widgets/neon_widgets.dart';
import '../../shared/widgets/loading_overlay.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final MapController _mapController = MapController();
  bool _isLoadingMap = true;
  bool _isFollowingUser = true;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      final granted = await ref.read(runProvider.notifier).requestLocationPermission();
      if (granted) {
        await ref.read(runProvider.notifier).fetchCurrentLocation();
      }
    } catch (e) {
      debugPrint('Error initializing map: $e');
    }
    
    if (mounted) {
      setState(() => _isLoadingMap = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final runState = ref.watch(runProvider);

    ref.listen(runProvider.select((s) => s.currentLocation), (previous, next) {
      if (next != null && _isFollowingUser) {
        _mapController.move(next, _mapController.camera.zoom);
      }
    });

    final initialCenter = runState.currentLocation ?? const LatLng(37.7749, -122.4194);
    final double gridSize = 0.002;
    final List<Polygon> territoryGrid = [];
    
    for (int i = -2; i <= 2; i++) {
      for (int j = -2; j <= 2; j++) {
        final double lat = initialCenter.latitude + (i * gridSize);
        final double lng = initialCenter.longitude + (j * gridSize);
        if (i == 0 && j == 0) continue;
        final bool isGreen = (i + j) % 3 == 0;
        final bool isRed = (i * j) % 2 == 1;
        
        if (isGreen || isRed) {
          territoryGrid.add(
            Polygon(
              points: [
                LatLng(lat, lng),
                LatLng(lat, lng + gridSize),
                LatLng(lat - gridSize, lng + gridSize),
                LatLng(lat - gridSize, lng),
              ],
              color: isGreen 
                  ? theme.colorScheme.primary.withAlpha(50) 
                  : theme.colorScheme.error.withAlpha(40),
              borderColor: isGreen 
                  ? theme.colorScheme.primary.withAlpha(180) 
                  : theme.colorScheme.error.withAlpha(150),
              borderStrokeWidth: 1.5,
            ),
          );
        }
      }
    }

    return Scaffold(
      body: FullScreenLoader(
        isLoading: _isLoadingMap,
        child: GestureDetector(
          onPanDown: (_) => setState(() => _isFollowingUser = false),
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: initialCenter,
                  initialZoom: 15.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                  onPositionChanged: (position, hasGesture) {
                    if (hasGesture && _isFollowingUser) {
                      setState(() => _isFollowingUser = false);
                    }
                  },
                ),
              children: [
                TileLayer(
                  urlTemplate: isDark 
                      ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
                      : 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.example.turfrun',
                  maxZoom: 20,
                  errorTileCallback: (tile, error, stackTrace) {
                    // Silently ignore tile errors (e.g., network issues)
                  },
                ),
                PolygonLayer(
                  polygons: territoryGrid,
                ),
                if (runState.routePoints.length >= 2)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: runState.routePoints,
                        strokeWidth: 4.0,
                        color: theme.colorScheme.primary,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    if (runState.currentLocation != null)
                      Marker(
                        point: runState.currentLocation!,
                        width: 24,
                        height: 24,
                        child: Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: theme.colorScheme.primary.withAlpha(100),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            
            // Top Stats Card
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TurfCard(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatItem(context, 'WEEKLY DIST', '24.5', 'KM'),
                        _buildVerticalDivider(context),
                        _buildStatItem(context, 'TIME', '2:14', 'HR'),
                        _buildVerticalDivider(context),
                        _buildStatItem(context, 'AVG PACE', "5'42\"", ''),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Start Run FAB — Central circular Play button matching demo
            if (runState.status == RunStatus.idle)
              Positioned(
                bottom: 80,
                left: 0,
                right: 0,
                child: Center(
                  child: TurfPlayButton(
                    onPressed: () async {
                      final router = GoRouter.of(context);
                      final granted = await ref.read(runProvider.notifier).requestLocationPermission();
                      if (granted) {
                        ref.read(runProvider.notifier).startRun();
                      }
                      router.go('/run/active');
                    },
                  ),
                ),
              ),

            // Map Controls
            Positioned(
              right: 16,
              bottom: 120,
              child: Column(
                children: [
                  _buildMapCircleButton(
                    context, 
                    Icons.layers_outlined,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  _buildMapCircleButton(
                    context, 
                    _isFollowingUser ? Icons.my_location : Icons.location_searching,
                    isActive: _isFollowingUser,
                    onTap: () {
                      if (runState.currentLocation != null) {
                        _mapController.move(runState.currentLocation!, 16.0);
                        setState(() => _isFollowingUser = true);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, String unit) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: 2),
              Text(
                unit,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildVerticalDivider(BuildContext context) {
    return Container(
      height: 24,
      width: 1,
      color: Theme.of(context).colorScheme.outline,
    );
  }

  Widget _buildMapCircleButton(BuildContext context, IconData icon, {VoidCallback? onTap, bool isActive = false}) {
    final theme = Theme.of(context);
    return TurfCard(
      padding: EdgeInsets.zero,
      borderRadius: 100,
      color: isActive ? theme.colorScheme.primary.withAlpha(20) : null,
      borderSide: isActive ? BorderSide(color: theme.colorScheme.primary, width: 1.5) : null,
      child: IconButton(
        icon: Icon(
          icon, 
          color: isActive ? theme.colorScheme.primary : theme.colorScheme.onSurface, 
          size: 22
        ),
        onPressed: onTap,
      ),
    );
  }
}

class ActiveRunOverlay extends ConsumerWidget {
  const ActiveRunOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final runState = ref.watch(runProvider);
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.4,
      minChildSize: 0.15,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return TurfCard(
          borderRadius: 24,
          padding: EdgeInsets.zero,
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Center(child: TurfRecordingBadge()),
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    Text(
                      'DISTANCE',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          runState.distance.toStringAsFixed(2),
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                            letterSpacing: -2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'KM',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSubStat(context, 'TIME', runState.formattedTime),
                  _buildSubStat(context, 'PACE', runState.formattedPace),
                ],
              ),
              const SizedBox(height: 48),
              Row(
                children: [
                  Expanded(
                    child: TurfButton(
                      label: runState.status == RunStatus.recording ? 'Pause' : 'Resume',
                      onPressed: () {
                        if (runState.status == RunStatus.recording) {
                          ref.read(runProvider.notifier).pauseRun();
                        } else {
                          ref.read(runProvider.notifier).resumeRun();
                        }
                      },
                      isSecondary: true,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TurfButton(
                      label: 'Stop',
                      onPressed: () {
                        ref.read(runProvider.notifier).stopRun();
                        context.push('/run-summary');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubStat(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
