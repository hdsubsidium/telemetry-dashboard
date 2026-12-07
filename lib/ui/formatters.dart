import '../models/geo_point.dart';
import '../models/telemetry_sample.dart';

/// `mm:ss`, or `h:mm:ss` once the session passes an hour.
String formatElapsed(Duration elapsed) {
  final hours = elapsed.inHours;
  final minutes = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
  return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
}

String _absFixed(double value) => value.abs().toStringAsFixed(5);

String formatLatitude(double latitude) =>
    '${_absFixed(latitude)}° ${latitude < 0 ? 'S' : 'N'}';

String formatLongitude(double longitude) =>
    '${_absFixed(longitude)}° ${longitude < 0 ? 'W' : 'E'}';

String formatPosition(GeoPoint point) =>
    '${formatLatitude(point.latitude)} · ${formatLongitude(point.longitude)}';

String linkLabel(LinkState state) => switch (state) {
  LinkState.connected => 'Connected',
  LinkState.degraded => 'Degraded',
  LinkState.lost => 'Link lost',
};

String formatLatency(int? latencyMs) =>
    latencyMs == null ? '—' : '$latencyMs ms';
