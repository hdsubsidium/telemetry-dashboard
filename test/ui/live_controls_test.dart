import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:telemetry_dashboard/simulation/telemetry_simulator.dart';
import 'package:telemetry_dashboard/state/telemetry_controller.dart';

import '../helpers/pump_dashboard.dart';

void main() {
  testWidgets('the wall-clock ticker feeds the dashboard', (tester) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 3),
    );
    addTearDown(controller.dispose);
    await pumpDashboard(tester, controller);

    controller.startTicking(interval: const Duration(milliseconds: 200));

    await tester.pump(const Duration(milliseconds: 650));
    expect(controller.history.length, greaterThanOrEqualTo(3));
    expect(find.text('Waiting for the first frame…'), findsNothing);

    controller.pause();
    final frozen = controller.history.length;
    await tester.pump(const Duration(seconds: 2));
    expect(controller.history.length, frozen);

    controller.resume();
    await tester.pump(const Duration(milliseconds: 450));
    expect(controller.history.length, greaterThan(frozen));

    controller.stopTicking();
  });

  testWidgets('pause and resume buttons drive the same state as the keyboard', (
    tester,
  ) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 3),
    );
    addTearDown(controller.dispose);
    await pumpDashboard(tester, controller);
    controller.advance();
    await tester.pump();

    await tester.tap(find.byKey(const Key('pause-resume-button')));
    await tester.pumpAndSettle();

    expect(controller.isPaused, isTrue);
    expect(find.text('PAUSED'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pause-resume-button')));
    await tester.pumpAndSettle();

    expect(controller.isRunning, isTrue);
    expect(find.text('LIVE'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
  });

  testWidgets('reset clears the history from the toolbar', (tester) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 3),
    );
    addTearDown(controller.dispose);
    await pumpDashboard(tester, controller);
    controller.advance();
    await tester.pump();

    await tester.tap(find.byKey(const Key('reset-button')));
    await tester.pumpAndSettle();

    expect(controller.history, isEmpty);
    expect(find.text('Waiting for the first frame…'), findsOneWidget);
  });
}
