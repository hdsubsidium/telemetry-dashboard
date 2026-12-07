import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:telemetry_dashboard/simulation/telemetry_simulator.dart';
import 'package:telemetry_dashboard/state/telemetry_controller.dart';
import 'package:telemetry_dashboard/ui/formatters.dart';

import '../helpers/pump_dashboard.dart';

void main() {
  testWidgets('shows the shell before the first frame arrives', (tester) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 4),
    );
    addTearDown(controller.dispose);

    await pumpDashboard(tester, controller);

    expect(find.text('Telemetry Dashboard'), findsOneWidget);
    expect(find.text('SIMULATED'), findsOneWidget);
    expect(find.text('Waiting for the first frame…'), findsOneWidget);
    expect(find.byKey(const Key('link-badge')), findsOneWidget);
    expect(find.text('Link lost'), findsNothing);
  });

  testWidgets('renders the latest telemetry after a frame arrives', (
    tester,
  ) async {
    final simulator = TelemetrySimulator(seed: 4);
    final controller = TelemetryController(simulator: simulator);
    addTearDown(controller.dispose);
    await pumpDashboard(tester, controller);

    controller.advance();
    await tester.pump();
    final sample = controller.latest!;

    expect(sample.batteryPercent, lessThan(100));
    expect(find.text(sample.batteryPercent.toStringAsFixed(1)), findsOneWidget);
    expect(find.text(sample.altitudeMeters.toStringAsFixed(1)), findsOneWidget);
    expect(find.text(sample.velocityMps.toStringAsFixed(1)), findsOneWidget);
    expect(find.text(formatLatitude(sample.position.latitude)), findsOneWidget);
    expect(
      find.text(formatLongitude(sample.position.longitude)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('link-badge')),
        matching: find.text('Connected'),
      ),
      findsOneWidget,
    );
    expect(find.text(formatElapsed(sample.elapsed)), findsOneWidget);
    expect(find.text('Waiting for the first frame…'), findsNothing);
  });

  testWidgets('keeps the newest value when the stream advances', (
    tester,
  ) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 4),
    );
    addTearDown(controller.dispose);
    await pumpDashboard(tester, controller);

    controller.advance();
    await tester.pump();
    final first = controller.latest!;
    controller.advance();
    await tester.pump();
    final second = controller.latest!;

    expect(second, isNot(equals(first)));
    expect(controller.history, hasLength(2));
    expect(find.text(second.altitudeMeters.toStringAsFixed(1)), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });
}
