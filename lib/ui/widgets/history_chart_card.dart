import 'package:material_ui/material_ui.dart';

import '../../models/metric_series.dart';
import '../../models/telemetry_metric.dart';
import '../../models/telemetry_sample.dart';
import '../formatters.dart';
import '../theme.dart';
import 'history_chart.dart';

/// Chart panel with a metric switch and a live window summary.
class HistoryChartCard extends StatelessWidget {
  const HistoryChartCard({
    super.key,
    required this.history,
    required this.metric,
    required this.onMetricChanged,
    required this.paused,
  });

  final List<TelemetrySample> history;
  final TelemetryMetric metric;
  final ValueChanged<TelemetryMetric> onMetricChanged;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final stats = SeriesStats.from(history, metric);
    final accent = Palette.forMetric(metric);
    final window = history.isEmpty
        ? 'no frames yet'
        : '${formatElapsed(history.first.elapsed)} → ${formatElapsed(history.last.elapsed)}';

    return Container(
      key: const Key('chart-card'),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        color: Palette.panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'History',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              Text(
                window,
                key: const Key('chart-window'),
                style: const TextStyle(
                  color: Palette.muted,
                  fontSize: 11,
                  fontFeatures: kTabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final m in TelemetryMetric.values) ...[
                  _MetricChip(
                    key: Key('chart-series-${m.name}'),
                    label: m.label,
                    color: Palette.forMetric(m),
                    selected: m == metric,
                    onTap: () => onMetricChanged(m),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  stats == null
                      ? '—'
                      : '${metric.format(stats.min)} – ${metric.format(stats.max)} ${metric.unit}',
                  key: const Key('chart-range'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                paused ? 'frozen' : 'last ${history.length} frames',
                style: const TextStyle(color: Palette.muted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: history.isEmpty
                ? const Center(
                    child: Text(
                      'Waiting for the first frame…',
                      style: TextStyle(color: Palette.muted, fontSize: 13),
                    ),
                  )
                : CustomPaint(
                    key: const Key('history-chart'),
                    size: Size.infinite,
                    painter: HistoryChartPainter(
                      values: [for (final s in history) metric.valueOf(s)],
                      color: accent,
                      unit: metric.unit,
                      startLabel: formatElapsed(history.first.elapsed),
                      endLabel: formatElapsed(history.last.elapsed),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    super.key,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? color.withValues(alpha: 0.55) : Palette.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: selected ? color : Palette.muted,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Palette.text : Palette.muted,
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
