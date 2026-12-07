import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:telemetry_dashboard/state/telemetry_controller.dart';
import 'package:telemetry_dashboard/ui/dashboard_page.dart';

/// Pumps the dashboard at a fixed surface size so layout is deterministic.
Future<void> pumpDashboard(
  WidgetTester tester,
  TelemetryController controller, {
  Size size = const Size(1280, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: DashboardPage(controller: controller),
    ),
  );
  await tester.pump();
}
