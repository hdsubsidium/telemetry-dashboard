import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telemetry_dashboard/simulation/telemetry_simulator.dart';
import 'package:telemetry_dashboard/state/telemetry_controller.dart';

import '../helpers/pump_dashboard.dart';

void main() {
  testWidgets('space pauses and resumes the stream', (tester) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 6),
    );
    addTearDown(controller.dispose);
    await pumpDashboard(tester, controller);
    controller.advance();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();

    expect(controller.isPaused, isTrue);
    expect(find.text('PAUSED'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();

    expect(controller.isRunning, isTrue);
    expect(find.text('LIVE'), findsOneWidget);
  });

  testWidgets('R resets the history', (tester) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 6),
    );
    addTearDown(controller.dispose);
    await pumpDashboard(tester, controller);
    controller.advance();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
    await tester.pump();

    expect(controller.history, isEmpty);
    expect(find.text('Waiting for the first frame…'), findsOneWidget);
  });
}
