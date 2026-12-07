import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/metric_series.dart';
import '../models/telemetry_metric.dart';
import '../models/telemetry_sample.dart';
import '../state/telemetry_controller.dart';
import 'formatters.dart';
import 'theme.dart';
import 'widgets/history_chart_card.dart';
import 'widgets/link_badge.dart';
import 'widgets/metric_card.dart';
import 'widgets/status_cards.dart';

/// Responsive ground-station console for the simulated flight.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.controller});

  final TelemetryController controller;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  TelemetryMetric _metric = TelemetryMetric.altitude;

  static const double _wideBreakpoint = 900;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space):
            widget.controller.toggle,
        const SingleActivator(LogicalKeyboardKey.keyR): widget.controller.reset,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: SafeArea(
            child: ListenableBuilder(
              listenable: widget.controller,
              builder: (context, _) {
                final controller = widget.controller;
                final history = controller.history;
                final latest = controller.latest;

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= _wideBreakpoint;
                    final padding = wide ? 24.0 : 16.0;

                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(padding, 18, padding, 28),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Header(
                                controller: controller,
                                latest: latest,
                                wide: wide,
                              ),
                              if (latest?.linkState == LinkState.lost) ...[
                                const SizedBox(height: 14),
                                const _LinkLostBanner(),
                              ],
                              const SizedBox(height: 20),
                              if (wide)
                                _WideBody(
                                  controller: controller,
                                  history: history,
                                  latest: latest,
                                  metric: _metric,
                                  onMetricChanged: _selectMetric,
                                )
                              else
                                _NarrowBody(
                                  controller: controller,
                                  history: history,
                                  latest: latest,
                                  metric: _metric,
                                  onMetricChanged: _selectMetric,
                                ),
                              const SizedBox(height: 16),
                              const _FooterNote(),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _selectMetric(TelemetryMetric metric) =>
      setState(() => _metric = metric);
}

class _WideBody extends StatelessWidget {
  const _WideBody({
    required this.controller,
    required this.history,
    required this.latest,
    required this.metric,
    required this.onMetricChanged,
  });

  final TelemetryController controller;
  final List<TelemetrySample> history;
  final TelemetrySample? latest;
  final TelemetryMetric metric;
  final ValueChanged<TelemetryMetric> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const Key('dashboard-wide'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: SizedBox(
            height: 620,
            child: HistoryChartCard(
              history: history,
              metric: metric,
              onMetricChanged: onMetricChanged,
              paused: controller.isPaused,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 4,
          child: Column(
            children: [
              _MetricGrid(controller: controller, latest: latest),
              const SizedBox(height: 12),
              PositionCard(sample: latest),
              const SizedBox(height: 12),
              LinkCard(sample: latest, paused: controller.isPaused),
            ],
          ),
        ),
      ],
    );
  }
}

class _NarrowBody extends StatelessWidget {
  const _NarrowBody({
    required this.controller,
    required this.history,
    required this.latest,
    required this.metric,
    required this.onMetricChanged,
  });

  final TelemetryController controller;
  final List<TelemetrySample> history;
  final TelemetrySample? latest;
  final TelemetryMetric metric;
  final ValueChanged<TelemetryMetric> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('dashboard-narrow'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MetricGrid(controller: controller, latest: latest),
        const SizedBox(height: 12),
        SizedBox(
          height: 300,
          child: HistoryChartCard(
            history: history,
            metric: metric,
            onMetricChanged: onMetricChanged,
            paused: controller.isPaused,
          ),
        ),
        const SizedBox(height: 12),
        PositionCard(sample: latest),
        const SizedBox(height: 12),
        LinkCard(sample: latest, paused: controller.isPaused),
      ],
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.controller, required this.latest});

  final TelemetryController controller;
  final TelemetrySample? latest;

  @override
  Widget build(BuildContext context) {
    final history = controller.history;
    final paused = controller.isPaused;
    String valueOf(TelemetryMetric metric) {
      final sample = latest;
      return sample == null ? '—' : metric.format(metric.valueOf(sample));
    }

    String statsFor(TelemetryMetric metric) {
      final stats = SeriesStats.from(history, metric);
      if (stats == null) {
        return 'awaiting data';
      }
      return 'avg ${metric.format(stats.average)}${metric.unit} · low ${metric.format(stats.min)}';
    }

    return Column(
      children: [
        SizedBox(
          height: 136,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: MetricCard(
                  key: const Key('metric-battery'),
                  title: 'Battery',
                  icon: Icons.battery_std,
                  value: valueOf(TelemetryMetric.battery),
                  unit: '%',
                  accent: Palette.battery,
                  caption: statsFor(TelemetryMetric.battery),
                  dimmed: paused,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  key: const Key('metric-altitude'),
                  title: 'Altitude',
                  icon: Icons.terrain,
                  value: valueOf(TelemetryMetric.altitude),
                  unit: 'm',
                  accent: Palette.altitude,
                  caption: statsFor(TelemetryMetric.altitude),
                  dimmed: paused,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 136,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: MetricCard(
                  key: const Key('metric-velocity'),
                  title: 'Ground speed',
                  icon: Icons.speed,
                  value: valueOf(TelemetryMetric.velocity),
                  unit: 'm/s',
                  accent: Palette.velocity,
                  caption: statsFor(TelemetryMetric.velocity),
                  dimmed: paused,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  key: const Key('metric-session'),
                  title: 'Session',
                  icon: Icons.timelapse,
                  value: '${history.length}',
                  unit: 'frames',
                  accent: Palette.accent,
                  caption:
                      'elapsed ${formatElapsed(latest?.elapsed ?? Duration.zero)}',
                  dimmed: paused,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.controller,
    required this.latest,
    required this.wide,
  });

  final TelemetryController controller;
  final TelemetrySample? latest;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Flexible(
              child: Text(
                'Telemetry Dashboard',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.4,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const _SimulatedChip(),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Deterministic flight replay · simulated data only',
          style: TextStyle(color: Palette.muted, fontSize: 12),
        ),
      ],
    );

    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LinkBadge(key: const Key('link-badge'), state: latest?.linkState),
        const SizedBox(width: 12),
        _StreamPill(paused: controller.isPaused),
        const SizedBox(width: 12),
        Text(
          formatElapsed(latest?.elapsed ?? Duration.zero),
          key: const Key('session-clock'),
          style: const TextStyle(
            color: Palette.text,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            fontFeatures: kTabularFigures,
          ),
        ),
        const SizedBox(width: 14),
        _ControlButton(
          key: const Key('reset-button'),
          icon: Icons.restart_alt,
          label: 'Reset',
          onPressed: controller.reset,
        ),
        const SizedBox(width: 8),
        _ControlButton(
          key: const Key('pause-resume-button'),
          icon: controller.isPaused
              ? Icons.play_arrow_rounded
              : Icons.pause_rounded,
          label: controller.isPaused ? 'Resume' : 'Pause',
          emphasised: true,
          onPressed: controller.toggle,
        ),
      ],
    );

    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: title),
          controls,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title,
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: controls,
        ),
      ],
    );
  }
}

class _SimulatedChip extends StatelessWidget {
  const _SimulatedChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Palette.panelAlt,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Palette.border),
      ),
      child: const Text(
        'SIMULATED',
        style: TextStyle(
          color: Palette.muted,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _StreamPill extends StatelessWidget {
  const _StreamPill({required this.paused});

  final bool paused;

  @override
  Widget build(BuildContext context) {
    final color = paused ? Palette.warning : Palette.accent;
    return Container(
      key: const Key('stream-status'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        paused ? 'PAUSED' : 'LIVE',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.emphasised = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final foreground = emphasised ? const Color(0xFF04110F) : Palette.text;
    final background = emphasised ? Palette.accent : Palette.panelAlt;

    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: emphasised ? Colors.transparent : Palette.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LinkLostBanner extends StatelessWidget {
  const _LinkLostBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('link-lost-banner'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Palette.danger.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Palette.danger.withValues(alpha: 0.45)),
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi_off_rounded, size: 16, color: Palette.danger),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Telemetry link lost — readouts are simulated, not received',
              style: TextStyle(
                color: Palette.danger,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterNote extends StatelessWidget {
  const _FooterNote();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Simulated telemetry only — every value comes from a seeded in-app '
      'flight model, with no live aircraft or radio link.\n'
      'Keys: Space pause/resume · R reset.',
      style: TextStyle(color: Palette.muted, fontSize: 10.5, height: 1.4),
    );
  }
}
