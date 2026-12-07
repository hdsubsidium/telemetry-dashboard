import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:telemetry_dashboard/simulation/telemetry_simulator.dart';
import 'package:telemetry_dashboard/state/telemetry_controller.dart';

import '../helpers/pump_dashboard.dart';

void main() {
  testWidgets('phones stack the readouts above the chart', (tester) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 8),
    );
    addTearDown(controller.dispose);
    controller.advance();

    await pumpDashboard(tester, controller, size: const Size(400, 900));

    expect(find.byKey(const Key('dashboard-narrow')), findsOneWidget);
    expect(find.byKey(const Key('dashboard-wide')), findsNothing);
    expect(find.byKey(const Key('chart-card')), findsOneWidget);
    for (final key in ['battery', 'altitude', 'velocity', 'session']) {
      expect(find.byKey(Key('metric-$key')), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow layout survives a short viewport without overflowing', (
    tester,
  ) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 8),
    );
    addTearDown(controller.dispose);
    controller.advance();

    await pumpDashboard(tester, controller, size: const Size(360, 560));
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -200),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('tablets and desktops place the chart beside the cards', (
    tester,
  ) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 8),
    );
    addTearDown(controller.dispose);
    controller.advance();

    await pumpDashboard(tester, controller, size: const Size(1280, 900));

    expect(find.byKey(const Key('dashboard-wide')), findsOneWidget);
    expect(find.byKey(const Key('dashboard-narrow')), findsNothing);

    final chart = tester.getTopLeft(find.byKey(const Key('chart-card')));
    final cards = tester.getTopLeft(find.byKey(const Key('metric-battery')));
    expect(cards.dx, greaterThan(chart.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the 900 px breakpoint flips the layout', (tester) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 8),
    );
    addTearDown(controller.dispose);

    await pumpDashboard(tester, controller, size: const Size(899, 900));
    expect(find.byKey(const Key('dashboard-narrow')), findsOneWidget);

    await pumpDashboard(tester, controller, size: const Size(900, 900));
    expect(find.byKey(const Key('dashboard-wide')), findsOneWidget);
  });
}
