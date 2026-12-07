import 'package:flutter_test/flutter_test.dart';
import 'package:telemetry_dashboard/simulation/telemetry_simulator.dart';

void main() {
  group('TelemetrySimulator determinism', () {
    test('replaying the same seed yields an identical sequence', () {
      final first = TelemetrySimulator(
        seed: 42,
        interval: const Duration(milliseconds: 500),
      );
      final second = TelemetrySimulator(
        seed: 42,
        interval: const Duration(milliseconds: 500),
      );

      final a = List.generate(20, (_) => first.next());
      final b = List.generate(20, (_) => second.next());

      expect(a, equals(b));
    });

    test('a different seed yields a different sequence', () {
      final a = TelemetrySimulator(seed: 1).next();
      final b = TelemetrySimulator(seed: 2).next();

      expect(a, isNot(equals(b)));
    });

    test('elapsed time advances by the configured interval', () {
      final sim = TelemetrySimulator(
        seed: 7,
        interval: const Duration(milliseconds: 250),
      );

      final samples = List.generate(4, (_) => sim.next());

      expect(samples.map((s) => s.elapsed.inMilliseconds), [
        250,
        500,
        750,
        1000,
      ]);
    });

    test('rejects a non-positive interval', () {
      expect(
        () => TelemetrySimulator(interval: Duration.zero),
        throwsArgumentError,
      );
      expect(
        () => TelemetrySimulator(interval: const Duration(milliseconds: -100)),
        throwsArgumentError,
      );
    });
  });
}
