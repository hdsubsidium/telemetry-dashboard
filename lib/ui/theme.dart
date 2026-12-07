import 'package:material_ui/material_ui.dart';

import '../models/telemetry_metric.dart';

/// Instrument-panel palette shared by every widget.
abstract final class Palette {
  static const Color background = Color(0xFF070B10);
  static const Color panel = Color(0xFF0E1620);
  static const Color panelAlt = Color(0xFF131D29);
  static const Color border = Color(0xFF1D2A38);
  static const Color text = Color(0xFFE9F0F7);
  static const Color muted = Color(0xFF8FA1B4);
  static const Color accent = Color(0xFF33D6BE);
  static const Color battery = Color(0xFF53E08B);
  static const Color altitude = Color(0xFF5AB6FF);
  static const Color velocity = Color(0xFFB68BFF);
  static const Color warning = Color(0xFFF5B84B);
  static const Color danger = Color(0xFFFF6B6B);

  static Color forMetric(TelemetryMetric metric) => switch (metric) {
    TelemetryMetric.battery => battery,
    TelemetryMetric.altitude => altitude,
    TelemetryMetric.velocity => velocity,
  };
}

ThemeData buildTelemetryTheme() {
  const scheme = ColorScheme.dark(
    primary: Palette.accent,
    onPrimary: Color(0xFF04110F),
    secondary: Palette.altitude,
    surface: Palette.panel,
    onSurface: Palette.text,
    error: Palette.danger,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.background,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Palette.text,
      displayColor: Palette.text,
    ),
    dividerColor: Palette.border,
    splashFactory: InkSparkle.splashFactory,
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 400),
    ),
  );
}

/// Monospaced, tabular figures keep live numbers from jittering.
const List<FontFeature> kTabularFigures = [FontFeature.tabularFigures()];
