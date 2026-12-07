import 'dart:math' as math;

import '../models/geo_point.dart';
import '../models/telemetry_sample.dart';

/// Seeded, wall-clock-independent source of simulated flight telemetry.
///
/// A session is a function of [seed] and the number of frames produced, so the
/// same seed always replays exactly the same flight, including link dropouts.
class TelemetrySimulator {
  TelemetrySimulator({
    this.seed = 7,
    this.interval = const Duration(milliseconds: 500),
  }) {
    if (interval <= Duration.zero) {
      throw ArgumentError.value(interval, 'interval', 'must be positive');
    }
  }

  final int seed;

  /// Simulated time between frames.
  final Duration interval;

  late final math.Random _random = math.Random(seed);

  Duration _elapsed = Duration.zero;

  /// Local east/north offset from home, in metres.
  double _east = 0;
  double _north = 0;
  double _headingRadians = 0;
  double _battery = 100;
  double _linkSecondsLeft = 18;
  LinkState _linkState = LinkState.connected;

  static const GeoPoint _home = GeoPoint(41.0082, 28.9784);
  static const double _earthRadiusMeters = 6371008.8;

  /// Angular rate of the demo orbit, chosen so the ground track is a wide
  /// circle that keeps the aircraft near home.
  static const double _turnRateRadPerSecond = 2 * math.pi / 240;

  TelemetrySample next() {
    final dt = interval.inMilliseconds / 1000.0;
    _elapsed += interval;
    final t = _elapsed.inMilliseconds / 1000.0;

    final speed = _speedAt(t);
    _headingRadians =
        (_headingRadians + _turnRateRadPerSecond * dt) % (2 * math.pi);
    _east += math.sin(_headingRadians) * speed * dt;
    _north += math.cos(_headingRadians) * speed * dt;

    _battery = math.max(0, _battery - _drainRatePerSecond(t) * dt);

    _advanceLink(dt);
    final latency = switch (_linkState) {
      LinkState.connected => 26 + _random.nextInt(34),
      LinkState.degraded => 210 + _random.nextInt(390),
      LinkState.lost => null,
    };

    return TelemetrySample(
      elapsed: _elapsed,
      batteryPercent: _battery,
      altitudeMeters: _altitudeAt(t),
      velocityMps: speed,
      position: _positionOf(_east, _north),
      linkState: _linkState,
      latencyMs: latency,
    );
  }

  double _speedAt(double t) {
    final speed =
        12.5 +
        3.0 * math.sin(t / 17) +
        1.4 * math.sin(t / 5.3) +
        _random.nextDouble() * 0.2;
    return speed.clamp(6.0, 20.0);
  }

  double _altitudeAt(double t) {
    final altitude =
        118 +
        28 * math.sin(t / 55) +
        7 * math.sin(t / 9 + 0.7) +
        _random.nextDouble() * 0.8;
    return altitude.clamp(0.0, 400.0);
  }

  double _drainRatePerSecond(double t) => 0.11 + 0.03 * math.sin(t / 40) + 0.02;

  GeoPoint _positionOf(double east, double north) {
    final latRadians = _home.latitude * math.pi / 180;
    final latitude =
        _home.latitude + (north / _earthRadiusMeters) * 180 / math.pi;
    final longitude =
        _home.longitude +
        (east / (_earthRadiusMeters * math.cos(latRadians))) * 180 / math.pi;
    return GeoPoint(latitude, longitude);
  }

  /// Cycles the link through short outages and high-latency spells.
  void _advanceLink(double dt) {
    _linkSecondsLeft -= dt;
    if (_linkSecondsLeft > 0) {
      return;
    }
    final roll = _random.nextDouble();
    if (roll < 0.70) {
      _linkState = LinkState.connected;
      _linkSecondsLeft = 10 + _random.nextDouble() * 18;
    } else if (roll < 0.88) {
      _linkState = LinkState.degraded;
      _linkSecondsLeft = 2.5 + _random.nextDouble() * 4;
    } else {
      _linkState = LinkState.lost;
      _linkSecondsLeft = 1.5 + _random.nextDouble() * 2.5;
    }
  }
}
