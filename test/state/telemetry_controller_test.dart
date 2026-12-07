import 'package:flutter_test/flutter_test.dart';
import 'package:telemetry_dashboard/models/telemetry_sample.dart';
import 'package:telemetry_dashboard/simulation/telemetry_simulator.dart';
import 'package:telemetry_dashboard/state/telemetry_controller.dart';

void main() {
  group('TelemetryController', () {
    test('starts live with no history', () {
      final controller = TelemetryController(
        simulator: TelemetrySimulator(seed: 1),
      );

      expect(controller.isRunning, isTrue);
      expect(controller.isPaused, isFalse);
      expect(controller.history, isEmpty);
      expect(controller.latest, isNull);
    });

    test('advance appends one sample and notifies listeners', () {
      final controller = TelemetryController(
        simulator: TelemetrySimulator(seed: 1),
      );
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.advance();

      expect(controller.history, hasLength(1));
      expect(controller.latest, isNotNull);
      expect(notifications, 1);
    });

    test('history keeps only the newest frames up to the limit', () {
      final controller = TelemetryController(
        simulator: TelemetrySimulator(seed: 1),
        historyLimit: 3,
      );

      for (var i = 0; i < 6; i++) {
        controller.advance();
      }
      final samples = controller.history;

      expect(samples, hasLength(3));
      expect(samples.last.elapsed, const Duration(milliseconds: 3000));
      expect(samples.first.elapsed, const Duration(milliseconds: 2000));
    });

    test('pause freezes history and resume continues from the same clock', () {
      final controller = TelemetryController(
        simulator: TelemetrySimulator(seed: 1),
      );
      controller.advance();
      controller.advance();
      final beforePause = controller.latest!;

      controller.pause();
      controller.advance();
      controller.advance();

      expect(controller.isPaused, isTrue);
      expect(controller.isRunning, isFalse);
      expect(controller.history, hasLength(2));
      expect(controller.latest, beforePause);

      controller.resume();
      expect(controller.isRunning, isTrue);
      controller.advance();

      expect(controller.history, hasLength(3));
      expect(
        controller.latest!.elapsed - beforePause.elapsed,
        const Duration(milliseconds: 500),
      );
    });

    test('toggle flips between live and paused', () {
      final controller = TelemetryController(
        simulator: TelemetrySimulator(seed: 1),
      );

      controller.toggle();
      expect(controller.isPaused, isTrue);
      controller.toggle();
      expect(controller.isPaused, isFalse);
    });

    test('reset clears history and replays the seeded flight', () {
      final simulator = TelemetrySimulator(seed: 12);
      final controller = TelemetryController(simulator: simulator);
      for (var i = 0; i < 4; i++) {
        controller.advance();
      }

      controller.reset();

      expect(controller.history, isEmpty);
      expect(controller.isRunning, isTrue);

      final fresh = TelemetrySimulator(seed: 12);
      controller.advance();
      expect(controller.latest, equals(fresh.next()));
    });

    test('reset works while paused but does not resume the stream', () {
      final controller = TelemetryController(
        simulator: TelemetrySimulator(seed: 2),
      );
      controller.advance();
      controller.pause();

      controller.reset();

      expect(controller.history, isEmpty);
      expect(controller.isPaused, isTrue);
      controller.advance();
      expect(controller.history, isEmpty);
    });

    test('paused controller can still be read for its last sample', () {
      final controller = TelemetryController(
        simulator: TelemetrySimulator(seed: 2),
      );
      controller.advance();
      final sample = controller.latest;
      controller.pause();

      expect(controller.latest, sample);
      expect(controller.latest, isA<TelemetrySample>());
    });

    test('rejects non-positive historyLimit or tick interval', () {
      expect(() => TelemetryController(historyLimit: 0), throwsArgumentError);
      expect(() => TelemetryController(historyLimit: -5), throwsArgumentError);

      final controller = TelemetryController(
        simulator: TelemetrySimulator(seed: 1),
      );
      addTearDown(controller.dispose);
      expect(
        () => controller.startTicking(interval: Duration.zero),
        throwsArgumentError,
      );
    });

    test('dispose is idempotent and suppresses further mutations', () {
      final controller = TelemetryController(
        simulator: TelemetrySimulator(seed: 1),
      );
      controller.advance();
      final countBefore = controller.history.length;

      controller.dispose();
      expect(controller.dispose, returnsNormally);

      controller.advance();
      controller.pause();
      controller.resume();
      controller.reset();
      expect(controller.history, hasLength(countBefore));
    });
  });
}
