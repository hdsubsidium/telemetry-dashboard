import 'package:flutter_test/flutter_test.dart';
import 'package:telemetry_dashboard/models/geo_point.dart';
import 'package:telemetry_dashboard/models/metric_series.dart';
import 'package:telemetry_dashboard/models/telemetry_metric.dart';
import 'package:telemetry_dashboard/models/telemetry_sample.dart';

TelemetrySample sample({
  required Duration t,
  double battery = 90,
  double altitude = 120,
  double velocity = 12,
}) {
  return TelemetrySample(
    elapsed: t,
    batteryPercent: battery,
    altitudeMeters: altitude,
    velocityMps: velocity,
    position: const GeoPoint(41.0, 29.0),
    linkState: LinkState.connected,
    latencyMs: 40,
  );
}

void main() {
  group('TelemetryMetric', () {
    test('reads the matching field from a sample', () {
      final s = sample(
        t: Duration.zero,
        battery: 88,
        altitude: 143,
        velocity: 11.5,
      );

      expect(TelemetryMetric.battery.valueOf(s), 88);
      expect(TelemetryMetric.altitude.valueOf(s), 143);
      expect(TelemetryMetric.velocity.valueOf(s), 11.5);
    });

    test('exposes display label and unit', () {
      expect(TelemetryMetric.battery.label, 'Battery');
      expect(TelemetryMetric.battery.unit, '%');
      expect(TelemetryMetric.altitude.label, 'Altitude');
      expect(TelemetryMetric.altitude.unit, 'm');
      expect(TelemetryMetric.velocity.label, 'Ground speed');
      expect(TelemetryMetric.velocity.unit, 'm/s');
    });

    test('formats values at a fixed precision', () {
      expect(TelemetryMetric.battery.format(82.44), '82.4');
      expect(TelemetryMetric.altitude.format(121.25), '121.3');
      expect(TelemetryMetric.velocity.format(12), '12.0');
    });
  });

  group('SeriesStats.from', () {
    test('summarises min, max, average and current', () {
      final samples = [
        sample(t: const Duration(seconds: 1), altitude: 100),
        sample(t: const Duration(seconds: 2), altitude: 160),
        sample(t: const Duration(seconds: 3), altitude: 130),
      ];

      final stats = SeriesStats.from(samples, TelemetryMetric.altitude)!;

      expect(stats.min, 100);
      expect(stats.max, 160);
      expect(stats.average, closeTo(130, 1e-9));
      expect(stats.current, 130);
    });

    test('returns null for an empty history', () {
      expect(SeriesStats.from(const [], TelemetryMetric.battery), isNull);
    });

    test('range is never zero so the chart can scale a flat series', () {
      final flat = List.generate(
        4,
        (i) => sample(t: Duration(seconds: i), battery: 77),
      );

      final stats = SeriesStats.from(flat, TelemetryMetric.battery)!;

      expect(stats.range, greaterThan(0));
    });

    test('trend compares the current value with the session average', () {
      final rising = [
        sample(t: const Duration(seconds: 1), altitude: 100),
        sample(t: const Duration(seconds: 2), altitude: 200),
      ];
      final falling = [
        sample(t: const Duration(seconds: 1), altitude: 200),
        sample(t: const Duration(seconds: 2), altitude: 100),
      ];

      expect(
        SeriesStats.from(rising, TelemetryMetric.altitude)!.trend,
        greaterThan(0),
      );
      expect(
        SeriesStats.from(falling, TelemetryMetric.altitude)!.trend,
        lessThan(0),
      );
    });
  });
}
