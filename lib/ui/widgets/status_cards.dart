import 'package:material_ui/material_ui.dart';

import '../../models/telemetry_sample.dart';
import '../formatters.dart';
import '../theme.dart';
import 'link_badge.dart';

/// Latitude/longitude readout for the latest fix.
class PositionCard extends StatelessWidget {
  const PositionCard({super.key, required this.sample});

  final TelemetrySample? sample;

  @override
  Widget build(BuildContext context) {
    final point = sample?.position;

    return Container(
      key: const Key('position-card'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Palette.panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardHeader(icon: Icons.public, title: 'Position'),
          const SizedBox(height: 10),
          _AxisRow(
            axis: 'LAT',
            value: point == null ? '—' : formatLatitude(point.latitude),
          ),
          const SizedBox(height: 6),
          _AxisRow(
            axis: 'LON',
            value: point == null ? '—' : formatLongitude(point.longitude),
          ),
          const SizedBox(height: 10),
          const Text(
            'WGS-84 · simulated orbit near Istanbul',
            style: TextStyle(color: Palette.muted, fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

/// Link health, latency and the age of the last frame.
class LinkCard extends StatelessWidget {
  const LinkCard({super.key, required this.sample, required this.paused});

  final TelemetrySample? sample;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final state = sample?.linkState;
    final lost = state == LinkState.lost;

    return Container(
      key: const Key('link-card'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Palette.panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: lost ? Palette.danger.withValues(alpha: 0.45) : Palette.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardHeader(icon: Icons.settings_input_antenna, title: 'Link'),
          const SizedBox(height: 10),
          Row(
            children: [
              if (state != null)
                LinkBadge(state: state, compact: true)
              else
                const Text(
                  'no data',
                  style: TextStyle(color: Palette.muted, fontSize: 12),
                ),
              const Spacer(),
              Text(
                formatLatency(sample?.latencyMs),
                style: const TextStyle(
                  color: Palette.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  fontFeatures: kTabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            lost
                ? 'No heartbeat — readouts are simulated, not received'
                : paused
                ? 'Stream paused by operator'
                : 'One-way latency · 0.5 s cadence',
            style: const TextStyle(color: Palette.muted, fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Palette.muted),
        const SizedBox(width: 7),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: Palette.muted,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}

class _AxisRow extends StatelessWidget {
  const _AxisRow({required this.axis, required this.value});

  final String axis;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 32,
          child: Text(
            axis,
            style: const TextStyle(
              color: Palette.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Palette.text,
            fontSize: 15,
            fontFeatures: kTabularFigures,
          ),
        ),
      ],
    );
  }
}
