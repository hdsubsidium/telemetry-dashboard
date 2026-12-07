import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/telemetry_sample.dart';
import '../simulation/telemetry_simulator.dart';

/// Owns the rolling telemetry history and the pause/resume state.
///
/// The controller is deliberately free of wall-clock reads: frames only enter
/// the history through [advance], which makes every UI state reproducible in
/// tests. [startTicking] is the single place that connects it to a [Timer].
class TelemetryController extends ChangeNotifier {
  TelemetryController({TelemetrySimulator? simulator, this.historyLimit = 240})
    : _simulator = simulator ?? TelemetrySimulator() {
    if (historyLimit <= 0) {
      throw ArgumentError.value(
        historyLimit,
        'historyLimit',
        'must be positive',
      );
    }
  }

  final int historyLimit;

  TelemetrySimulator _simulator;
  final List<TelemetrySample> _history = <TelemetrySample>[];
  bool _isRunning = true;
  bool _disposed = false;
  Timer? _timer;

  List<TelemetrySample> get history => List.unmodifiable(_history);

  TelemetrySample? get latest => _history.isEmpty ? null : _history.last;

  bool get isRunning => _isRunning;

  bool get isPaused => !_isRunning;

  /// Produces one frame if the stream is live.
  void advance() {
    if (_disposed || !_isRunning) {
      return;
    }
    _append(_simulator.next());
  }

  void pause() {
    if (_disposed || !_isRunning) {
      return;
    }
    _isRunning = false;
    notifyListeners();
  }

  void resume() {
    if (_disposed || _isRunning) {
      return;
    }
    _isRunning = true;
    notifyListeners();
  }

  void toggle() => _isRunning ? pause() : resume();

  /// Clears the chart and restarts the seeded flight from frame one.
  void reset() {
    if (_disposed) {
      return;
    }
    _simulator = TelemetrySimulator(
      seed: _simulator.seed,
      interval: _simulator.interval,
    );
    _history.clear();
    notifyListeners();
  }

  /// Advances the stream on a wall clock while the app is live.
  void startTicking({Duration? interval}) {
    if (_disposed) {
      return;
    }
    final tickInterval = interval ?? _simulator.interval;
    if (tickInterval <= Duration.zero) {
      throw ArgumentError.value(interval, 'interval', 'must be positive');
    }
    _timer?.cancel();
    _timer = Timer.periodic(tickInterval, (_) => advance());
  }

  void stopTicking() {
    _timer?.cancel();
    _timer = null;
  }

  void _append(TelemetrySample sample) {
    _history.add(sample);
    if (_history.length > historyLimit) {
      _history.removeRange(0, _history.length - historyLimit);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    stopTicking();
    super.dispose();
  }
}
