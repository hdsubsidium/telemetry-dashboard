import 'package:material_ui/material_ui.dart';

import 'state/telemetry_controller.dart';
import 'ui/dashboard_page.dart';
import 'ui/theme.dart';

/// Root widget. The controller is injected so tests can replay a fixed seed.
class TelemetryDashboardApp extends StatelessWidget {
  const TelemetryDashboardApp({super.key, required this.controller});

  final TelemetryController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Telemetry Dashboard',
      debugShowCheckedModeBanner: false,
      theme: buildTelemetryTheme(),
      home: DashboardPage(controller: controller),
    );
  }
}
