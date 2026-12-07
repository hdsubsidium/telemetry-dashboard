import 'telemetry_sample.dart';

/// The three numeric channels plotted by the dashboard.
enum TelemetryMetric {
  battery(label: 'Battery', unit: '%'),
  altitude(label: 'Altitude', unit: 'm'),
  velocity(label: 'Ground speed', unit: 'm/s');

  const TelemetryMetric({required this.label, required this.unit});

  final String label;
  final String unit;

  double valueOf(TelemetrySample sample) => switch (this) {
    TelemetryMetric.battery => sample.batteryPercent,
    TelemetryMetric.altitude => sample.altitudeMeters,
    TelemetryMetric.velocity => sample.velocityMps,
  };

  String format(double value) => value.toStringAsFixed(1);
}
