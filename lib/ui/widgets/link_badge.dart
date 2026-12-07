import 'package:material_ui/material_ui.dart';

import '../../models/telemetry_sample.dart';
import '../formatters.dart';
import '../theme.dart';

/// Small coloured dot plus a label describing the radio link.
class LinkBadge extends StatelessWidget {
  const LinkBadge({super.key, required this.state, this.compact = false});

  /// `null` means no frame has been received yet.
  final LinkState? state;
  final bool compact;

  static Color colorFor(LinkState? state) => switch (state) {
    LinkState.connected => Palette.accent,
    LinkState.degraded => Palette.warning,
    LinkState.lost => Palette.danger,
    null => Palette.muted,
  };

  static String labelFor(LinkState? state) =>
      state == null ? 'No link' : linkLabel(state);

  @override
  Widget build(BuildContext context) {
    final color = colorFor(state);
    final label = labelFor(state);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.38)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
