import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:telemetry_dashboard/models/metric_series.dart';
import 'package:telemetry_dashboard/models/telemetry_metric.dart';
import 'package:telemetry_dashboard/simulation/telemetry_simulator.dart';
import 'package:telemetry_dashboard/state/telemetry_controller.dart';
import 'package:telemetry_dashboard/ui/widgets/history_chart.dart';

import '../helpers/pump_dashboard.dart';

void main() {
  testWidgets('starts on altitude and plots the whole history', (tester) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 10),
    );
    addTearDown(controller.dispose);
    for (var i = 0; i < 5; i++) {
      controller.advance();
    }
    await pumpDashboard(tester, controller);

    final paint = tester.widget<CustomPaint>(
      find.byKey(const Key('history-chart')),
    );
    final painter = paint.painter! as HistoryChartPainter;

    expect(painter.values, [
      for (final s in controller.history) s.altitudeMeters,
    ]);
    expect(
      find.text(
        '${TelemetryMetric.altitude.format(SeriesStats.from(controller.history, TelemetryMetric.altitude)!.min)} – '
        '${TelemetryMetric.altitude.format(SeriesStats.from(controller.history, TelemetryMetric.altitude)!.max)} m',
      ),
      findsOneWidget,
    );
  });

  testWidgets('switching the chip replots battery and marks the chip', (
    tester,
  ) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 10),
    );
    addTearDown(controller.dispose);
    for (var i = 0; i < 4; i++) {
      controller.advance();
    }
    await pumpDashboard(tester, controller);

    await tester.tap(find.byKey(const Key('chart-series-battery')));
    await tester.pumpAndSettle();

    final paint = tester.widget<CustomPaint>(
      find.byKey(const Key('history-chart')),
    );
    final painter = paint.painter! as HistoryChartPainter;
    expect(painter.values, [
      for (final s in controller.history) s.batteryPercent,
    ]);
    expect(painter.unit, '%');

    final chip = tester.widget<Semantics>(
      find
          .descendant(
            of: find.byKey(const Key('chart-series-battery')),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(chip.properties.selected, isTrue);
  });

  testWidgets('the chart area shows a placeholder until a frame exists', (
    tester,
  ) async {
    final controller = TelemetryController(
      simulator: TelemetrySimulator(seed: 10),
    );
    addTearDown(controller.dispose);

    await pumpDashboard(tester, controller);

    expect(find.byKey(const Key('history-chart')), findsNothing);
    expect(find.text('Waiting for the first frame…'), findsOneWidget);
    expect(find.text('—'), findsWidgets);
  });
}
