import 'dart:math' as math;

import 'telemetry_metric.dart';
import 'telemetry_sample.dart';

/// Summary of one metric over the retained history.
class SeriesStats {
  const SeriesStats({
    required this.min,
    required this.max,
    required this.average,
    required this.current,
  });

  static SeriesStats? from(
    List<TelemetrySample> samples,
    TelemetryMetric metric,
  ) {
    if (samples.isEmpty) {
      return null;
    }
    var min = double.infinity;
    var max = double.negativeInfinity;
    var total = 0.0;
    for (final sample in samples) {
      final value = metric.valueOf(sample);
      if (value < min) min = value;
      if (value > max) max = value;
      total += value;
    }
    return SeriesStats(
      min: min,
      max: max,
      average: total / samples.length,
      current: metric.valueOf(samples.last),
    );
  }

  final double min;
  final double max;
  final double average;
  final double current;

  /// Vertical span used to scale the chart. Never zero, so a flat series still
  /// renders a line instead of dividing by zero.
  double get range => math.max(max - min, 1);

  /// Positive when the latest frame sits above the session average.
  double get trend => current - average;

  bool get isRising => trend > 0;
}
