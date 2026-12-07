import 'package:flutter_test/flutter_test.dart';
import 'package:telemetry_dashboard/models/geo_point.dart';
import 'package:telemetry_dashboard/models/telemetry_sample.dart';
import 'package:telemetry_dashboard/ui/formatters.dart';

void main() {
  group('formatElapsed', () {
    test('pads minutes and seconds to two digits', () {
      expect(formatElapsed(Duration.zero), '00:00');
      expect(formatElapsed(const Duration(seconds: 9)), '00:09');
      expect(formatElapsed(const Duration(minutes: 2, seconds: 7)), '02:07');
    });

    test('adds an hour field only when needed', () {
      expect(
        formatElapsed(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });
  });

  group('coordinate formatting', () {
    test('prints five decimals with hemisphere suffix', () {
      expect(formatLatitude(41.0082), '41.00820° N');
      expect(formatLatitude(-33.8688), '33.86880° S');
      expect(formatLongitude(28.9784), '28.97840° E');
      expect(formatLongitude(-70.6693), '70.66930° W');
    });

    test('joins both axes for display', () {
      expect(
        formatPosition(const GeoPoint(41.0082, 28.9784)),
        '41.00820° N · 28.97840° E',
      );
    });
  });

  group('link formatting', () {
    test('labels every link state', () {
      expect(linkLabel(LinkState.connected), 'Connected');
      expect(linkLabel(LinkState.degraded), 'Degraded');
      expect(linkLabel(LinkState.lost), 'Link lost');
    });

    test('shows a dash when latency is unknown', () {
      expect(formatLatency(42), '42 ms');
      expect(formatLatency(null), '—');
    });
  });
}
