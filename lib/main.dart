import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'state/telemetry_controller.dart';

void main() {
  runApp(const TelemetryBootstrap());
}

/// Creates the single controller, starts the wall-clock ticker and disposes it
/// with the app.
class TelemetryBootstrap extends StatefulWidget {
  const TelemetryBootstrap({super.key});

  @override
  State<TelemetryBootstrap> createState() => _TelemetryBootstrapState();
}

class _TelemetryBootstrapState extends State<TelemetryBootstrap> {
  late final TelemetryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TelemetryController()..startTicking();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TelemetryDashboardApp(controller: _controller);
  }
}
