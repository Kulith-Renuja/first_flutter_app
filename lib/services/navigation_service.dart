import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:vibration/vibration.dart';
import '../models/edge.dart';
import 'tts_service.dart';

/// Navigation states
enum NavigationState { idle, navigating, arrived }

/// Navigation service managing sensor inputs and path following
class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  factory NavigationService() => _instance;
  NavigationService._internal();

  final TtsService _tts = TtsService();

  // Navigation state
  NavigationState _state = NavigationState.idle;
  List<Edge> _path = [];
  int _currentEdgeIndex = 0;
  int _stepsRemaining = 0;
  double _targetDirection = 0;
  double _currentHeading = 0;

  // Sensor streams
  StreamSubscription<StepCount>? _stepSubscription;
  StreamSubscription<CompassEvent>? _compassSubscription;
  int _lastStepCount = 0;
  bool _isFirstStep = true;

  // Direction correction
  static const double directionTolerance = 30.0; // degrees
  DateTime? _lastDirectionWarning;
  static const Duration warningCooldown = Duration(seconds: 3);

  // Getters
  NavigationState get state => _state;
  int get stepsRemaining => _stepsRemaining;
  double get currentHeading => _currentHeading;
  double get targetDirection => _targetDirection;
  Edge? get currentEdge =>
      _currentEdgeIndex < _path.length ? _path[_currentEdgeIndex] : null;

  /// Start navigation with a given path
  Future<void> startNavigation(List<Edge> path) async {
    if (path.isEmpty) {
      await _tts.speak('No path found to destination');
      return;
    }

    _path = path;
    _currentEdgeIndex = 0;
    _state = NavigationState.navigating;
    _isFirstStep = true;

    // Initialize first edge
    final firstEdge = _path[0];
    _stepsRemaining = firstEdge.steps;
    _targetDirection = firstEdge.direction;

    // Start sensor listeners
    await _startSensorListeners();

    // Announce first instruction
    final totalSteps = _path.fold(0, (sum, edge) => sum + edge.steps);
    await _tts.speak(
      'Route calculated. Total distance: $totalSteps steps. ${firstEdge.instruction}',
    );
  }

  /// Start listening to sensors
  Future<void> _startSensorListeners() async {
    // Pedometer listener
    _stepSubscription = Pedometer.stepCountStream.listen(
      _onStepCount,
      onError: _onStepCountError,
    );

    // Compass listener
    _compassSubscription = FlutterCompass.events?.listen(
      _onCompassEvent,
      onError: _onCompassError,
    );
  }

  /// Handle step count events
  void _onStepCount(StepCount event) {
    if (_state != NavigationState.navigating) return;

    if (_isFirstStep) {
      _lastStepCount = event.steps;
      _isFirstStep = false;
      return;
    }

    // Calculate steps taken since last event
    final stepsTaken = event.steps - _lastStepCount;
    _lastStepCount = event.steps;

    if (stepsTaken > 0) {
      _stepsRemaining -= stepsTaken;

      // Check if we've reached the waypoint
      if (_stepsRemaining <= 0) {
        _onWaypointReached();
      }
    }
  }

  /// Handle step count errors
  void _onStepCountError(error) {
    print('Step count error: $error');
  }

  /// Handle compass events
  void _onCompassEvent(CompassEvent event) {
    if (_state != NavigationState.navigating) return;

    _currentHeading = event.heading ?? 0.0;

    // Check direction deviation
    final deviation = _calculateAngleDifference(
      _currentHeading,
      _targetDirection,
    );

    if (deviation.abs() > directionTolerance) {
      _announceDirectionCorrection(deviation);
    }
  }

  /// Handle compass errors
  void _onCompassError(error) {
    print('Compass error: $error');
  }

  /// Calculate the smallest angle difference between two headings
  double _calculateAngleDifference(double current, double target) {
    double diff = target - current;

    // Normalize to -180 to 180
    while (diff > 180) diff -= 360;
    while (diff < -180) diff += 360;

    return diff;
  }

  /// Announce direction correction with vibration
  Future<void> _announceDirectionCorrection(double deviation) async {
    // Cooldown to prevent spam
    final now = DateTime.now();
    if (_lastDirectionWarning != null &&
        now.difference(_lastDirectionWarning!) < warningCooldown) {
      return;
    }
    _lastDirectionWarning = now;

    // Vibrate
    final hasVibrator = await Vibration.hasVibrator() ?? false;
    if (hasVibrator) {
      Vibration.vibrate(duration: 200);
    }

    // Announce turn direction
    final direction = deviation > 0 ? 'right' : 'left';
    await _tts.speak('Turn $direction', priority: true);
  }

  /// Handle reaching a waypoint
  Future<void> _onWaypointReached() async {
    _currentEdgeIndex++;

    if (_currentEdgeIndex >= _path.length) {
      // Reached final destination
      await _onDestinationReached();
    } else {
      // Move to next edge
      final nextEdge = _path[_currentEdgeIndex];
      _stepsRemaining = nextEdge.steps;
      _targetDirection = nextEdge.direction;

      // Vibrate to signal waypoint
      final hasVibrator = await Vibration.hasVibrator() ?? false;
      if (hasVibrator) {
        Vibration.vibrate(duration: 500);
      }

      // Announce next instruction
      await _tts.speak('Waypoint reached. ${nextEdge.instruction}');
    }
  }

  /// Handle reaching final destination
  Future<void> _onDestinationReached() async {
    _state = NavigationState.arrived;
    await stopNavigation();

    // Vibrate pattern for arrival
    final hasVibrator = await Vibration.hasVibrator() ?? false;
    if (hasVibrator) {
      Vibration.vibrate(duration: 1000);
    }

    await _tts.speak('You have arrived at your destination');
  }

  /// Stop navigation and clean up
  Future<void> stopNavigation() async {
    _stepSubscription?.cancel();
    _compassSubscription?.cancel();
    _stepSubscription = null;
    _compassSubscription = null;

    if (_state == NavigationState.navigating) {
      _state = NavigationState.idle;
    }
  }

  /// Get direction name from degrees
  String getDirectionName(double degrees) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final index = ((degrees + 22.5) / 45).floor() % 8;
    return directions[index];
  }

  /// Dispose resources
  void dispose() {
    stopNavigation();
  }
}
