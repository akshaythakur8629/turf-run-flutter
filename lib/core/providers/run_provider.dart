import 'dart:async';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

// ── Model ─────────────────────────────────────────────────────────────────────

enum RunStatus { idle, recording, paused }

class RunState {
  final RunStatus status;
  final Duration duration;
  final double distance; // km
  final int calories;
  final List<LatLng> routePoints;
  final LatLng? currentLocation;

  RunState({
    this.status = RunStatus.idle,
    this.duration = Duration.zero,
    this.distance = 0.0,
    this.calories = 0,
    this.routePoints = const [],
    this.currentLocation,
  });

  RunState copyWith({
    RunStatus? status,
    Duration? duration,
    double? distance,
    int? calories,
    List<LatLng>? routePoints,
    LatLng? currentLocation,
  }) {
    return RunState(
      status: status ?? this.status,
      duration: duration ?? this.duration,
      distance: distance ?? this.distance,
      calories: calories ?? this.calories,
      routePoints: routePoints ?? this.routePoints,
      currentLocation: currentLocation ?? this.currentLocation,
    );
  }

  bool get isRecording => status == RunStatus.recording;
  bool get isPaused => status == RunStatus.paused;
  bool get isActive => status != RunStatus.idle;

  // Format: 00:07
  String get formattedTime {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  // Format: 5'20"
  String get formattedPace {
    if (distance < 0.01) return "5'20\""; // default display
    final paceMin = duration.inSeconds / 60.0 / distance;
    final minutes = paceMin.toInt();
    final seconds = ((paceMin - minutes) * 60).toInt().toString().padLeft(2, '0');
    return "$minutes'$seconds\"";
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final runProvider = StateNotifierProvider<RunController, RunState>((ref) {
  return RunController();
});

// ── Controller ────────────────────────────────────────────────────────────────

class RunController extends StateNotifier<RunState> {
  RunController() : super(RunState());

  Timer? _timer;
  StreamSubscription<Position>? _positionStream;

  // Calories: rough estimate 60 kcal/km
  int _calcCalories(double km) => (km * 60).round();

  Future<bool> requestLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }
    if (permission == LocationPermission.deniedForever) return false;
    return true;
  }

  Future<void> fetchCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      state = state.copyWith(
        currentLocation: LatLng(position.latitude, position.longitude),
      );
    } catch (_) {}
  }

  void startRun() {
    final initial = state.currentLocation != null ? [state.currentLocation!] : <LatLng>[];
    state = state.copyWith(
      status: RunStatus.recording,
      duration: Duration.zero,
      distance: 0.0,
      calories: 0,
      routePoints: initial,
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.status == RunStatus.recording) {
        state = state.copyWith(duration: state.duration + const Duration(seconds: 1));
      }
    });

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
      ),
    ).listen((position) {
      final newPoint = LatLng(position.latitude, position.longitude);
      if (state.status == RunStatus.recording) {
        final points = List<LatLng>.from(state.routePoints);
        double newDistance = state.distance;
        if (points.isNotEmpty) {
          newDistance += const Distance().as(LengthUnit.Kilometer, points.last, newPoint);
        }
        points.add(newPoint);
        state = state.copyWith(
          routePoints: points,
          distance: newDistance,
          calories: _calcCalories(newDistance),
          currentLocation: newPoint,
        );
      } else {
        state = state.copyWith(currentLocation: newPoint);
      }
    });
  }

  void pauseRun() => state = state.copyWith(status: RunStatus.paused);

  void resumeRun() => state = state.copyWith(status: RunStatus.recording);

  void stopRun() {
    _timer?.cancel();
    _positionStream?.cancel();
    // Keep last stats for the summary screen, just mark idle
    state = state.copyWith(status: RunStatus.idle);
  }

  void resetRun() {
    _timer?.cancel();
    _positionStream?.cancel();
    state = RunState(currentLocation: state.currentLocation);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _positionStream?.cancel();
    super.dispose();
  }
}
