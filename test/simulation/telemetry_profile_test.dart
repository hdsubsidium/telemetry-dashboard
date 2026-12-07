import 'package:flutter_test/flutter_test.dart';
import 'package:telemetry_dashboard/models/telemetry_sample.dart';
import 'package:telemetry_dashboard/simulation/telemetry_simulator.dart';

void main() {
  group('TelemetrySimulator flight envelope', () {
    test('battery decreases monotonically and clamps at zero', () {
      final sim = TelemetrySimulator(seed: 3);
      final samples = List.generate(4000, (_) => sim.next());

      for (var i = 1; i < samples.length; i++) {
        expect(
          samples[i].batteryPercent,
          lessThanOrEqualTo(samples[i - 1].batteryPercent),
          reason: 'battery must never recharge during a flight',
        );
      }
      expect(samples.last.batteryPercent, 0);
      expect(samples.every((s) => s.batteryPercent >= 0), isTrue);
    });

    test('battery drains visibly over two minutes', () {
      final sim = TelemetrySimulator(seed: 5);
      final samples = List.generate(240, (_) => sim.next()); // 240 x 500 ms
      final twoMinutes = samples.last.batteryPercent;

      expect(twoMinutes, lessThan(95));
      expect(twoMinutes, greaterThan(60));
    });

    test('altitude and speed stay inside a plausible envelope', () {
      final sim = TelemetrySimulator(seed: 9);
      final samples = List.generate(600, (_) => sim.next());

      for (final s in samples) {
        expect(s.altitudeMeters, inInclusiveRange(0, 400));
        expect(s.velocityMps, inInclusiveRange(0, 30));
        expect(s.latencyMs ?? 0, lessThanOrEqualTo(2000));
      }

      final altitudes = samples.map((s) => s.altitudeMeters);
      expect(
        altitudes.reduce((a, b) => a > b ? a : b) -
            altitudes.reduce((a, b) => a < b ? a : b),
        greaterThan(10),
      );
    });

    test('ground track distance matches reported ground speed', () {
      final sim = TelemetrySimulator(
        seed: 11,
        interval: const Duration(seconds: 1),
      );
      final samples = List.generate(120, (_) => sim.next());

      for (var i = 1; i < samples.length; i++) {
        final travelled = samples[i - 1].position.distanceTo(
          samples[i].position,
        );
        final expected =
            (samples[i - 1].velocityMps + samples[i].velocityMps) / 2;
        expect(
          travelled,
          closeTo(expected, expected * 0.35 + 2),
          reason:
              'frame $i moved ${travelled.toStringAsFixed(1)} m at '
              '${samples[i].velocityMps.toStringAsFixed(1)} m/s',
        );
        expect(travelled, greaterThan(0));
      }
    });

    test('the link visits connected, degraded and lost over five minutes', () {
      final sim = TelemetrySimulator(seed: 7);
      final samples = List.generate(600, (_) => sim.next());
      final states = samples.map((s) => s.linkState).toSet();

      expect(states, containsAll(LinkState.values));
    });

    test('a lost link reports no latency', () {
      final sim = TelemetrySimulator(seed: 7);
      final samples = List.generate(600, (_) => sim.next());

      for (final s in samples) {
        if (s.linkState == LinkState.lost) {
          expect(s.latencyMs, isNull);
        } else {
          expect(s.latencyMs, isNotNull);
          expect(s.latencyMs, greaterThan(0));
        }
      }
    });
  });
}
