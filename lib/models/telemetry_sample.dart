import 'geo_point.dart';

/// Health of the simulated telemetry link between the aircraft and the ground station.
enum LinkState { connected, degraded, lost }

/// One immutable telemetry frame produced by the simulator.
class TelemetrySample {
  const TelemetrySample({
    required this.elapsed,
    required this.batteryPercent,
    required this.altitudeMeters,
    required this.velocityMps,
    required this.position,
    required this.linkState,
    required this.latencyMs,
  });

  /// Simulated time since the session started.
  final Duration elapsed;
  final double batteryPercent;
  final double altitudeMeters;
  final double velocityMps;
  final GeoPoint position;
  final LinkState linkState;

  /// One-way link latency reported by the ground station, or `null` when the
  /// link is down and no measurement exists.
  final int? latencyMs;

  @override
  bool operator ==(Object other) =>
      other is TelemetrySample &&
      other.elapsed == elapsed &&
      other.batteryPercent == batteryPercent &&
      other.altitudeMeters == altitudeMeters &&
      other.velocityMps == velocityMps &&
      other.position == position &&
      other.linkState == linkState &&
      other.latencyMs == latencyMs;

  @override
  int get hashCode => Object.hash(
    elapsed,
    batteryPercent,
    altitudeMeters,
    velocityMps,
    position,
    linkState,
    latencyMs,
  );

  @override
  String toString() =>
      'TelemetrySample(t=${elapsed.inMilliseconds}ms, battery=$batteryPercent%, '
      'alt=${altitudeMeters}m, vel=${velocityMps}m/s, pos=$position, link=$linkState)';
}
