import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:telemetry_dashboard/models/telemetry_sample.dart';
import 'package:telemetry_dashboard/simulation/telemetry_simulator.dart';
import 'package:telemetry_dashboard/state/telemetry_controller.dart';

import '../helpers/pump_dashboard.dart';

/// Drives the seeded flight until the radio link is reported as lost.
TelemetryController controllerWithLostLink() {
  final controller = TelemetryController(
    simulator: TelemetrySimulator(seed: 7),
  );
  for (var i = 0; i < 600; i++) {
    controller.advance();
    if (controller.latest?.linkState == LinkState.lost) {
      return controller;
    }
  }
  throw StateError('seed 7 never dropped the link');
}

void main() {
  testWidgets('says readouts are simulated, not received, during a lost link', (
    tester,
  ) async {
    final controller = controllerWithLostLink();
    addTearDown(controller.dispose);

    await pumpDashboard(tester, controller);

    expect(controller.latest!.linkState, LinkState.lost);
    expect(find.byKey(const Key('link-lost-banner')), findsOneWidget);
    expect(
      find.text('Telemetry link lost — readouts are simulated, not received'),
      findsOneWidget,
    );
    expect(find.textContaining('last received'), findsNothing);

    // The simulator keeps producing frames during an outage, so the readouts
    // must keep changing rather than pretend to be held at the last packet.
    final beforeAdvance = controller.latest!;
    controller.advance();
    await tester.pump();

    expect(controller.latest!.linkState, LinkState.lost);
    expect(
      controller.latest!.altitudeMeters,
      isNot(equals(beforeAdvance.altitudeMeters)),
    );
    expect(
      find.text(controller.latest!.altitudeMeters.toStringAsFixed(1)),
      findsOneWidget,
    );
    expect(find.text('—'), findsWidgets); // latency is unknown while lost
  });

  testWidgets('hides the warning while the link is healthy', (tester) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 4),
    );
    addTearDown(controller.dispose);
    controller.advance();

    await pumpDashboard(tester, controller);

    expect(controller.latest!.linkState, LinkState.connected);
    expect(find.byKey(const Key('link-lost-banner')), findsNothing);
  });
}
