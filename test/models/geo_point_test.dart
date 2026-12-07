import 'package:flutter_test/flutter_test.dart';
import 'package:telemetry_dashboard/models/geo_point.dart';

void main() {
  group('GeoPoint.distanceTo', () {
    const istanbul = GeoPoint(41.0082, 28.9784);

    test('is zero for the same point', () {
      expect(istanbul.distanceTo(istanbul), 0);
    });

    test('one degree of latitude is roughly 111.2 km', () {
      const north = GeoPoint(42.0082, 28.9784);

      expect(istanbul.distanceTo(north), closeTo(111195, 400));
    });

    test('is symmetric', () {
      const other = GeoPoint(41.0510, 29.0200);

      expect(
        istanbul.distanceTo(other),
        closeTo(other.distanceTo(istanbul), 1e-6),
      );
    });

    test('accounts for longitude convergence at high latitude', () {
      const arcticA = GeoPoint(80.0, 10.0);
      const arcticB = GeoPoint(80.0, 11.0);
      const equatorA = GeoPoint(0.0, 10.0);
      const equatorB = GeoPoint(0.0, 11.0);

      // One degree of longitude is much shorter near the pole.
      expect(
        arcticA.distanceTo(arcticB),
        lessThan(equatorA.distanceTo(equatorB) * 0.25),
      );
    });

    test('handles antipodal points without NaN', () {
      const a = GeoPoint(0.0, 0.0);
      const b = GeoPoint(0.0, 180.0);
      final distance = a.distanceTo(b);

      expect(distance.isFinite, isTrue);
      expect(distance, closeTo(20015114, 1000));
    });
  });

  group('GeoPoint.bearingTo', () {
    const origin = GeoPoint(0.0, 0.0);

    test('returns cardinal bearings in [0, 360)', () {
      expect(origin.bearingTo(const GeoPoint(1.0, 0.0)), closeTo(0, 1e-6));
      expect(origin.bearingTo(const GeoPoint(0.0, 1.0)), closeTo(90, 1e-6));
      expect(origin.bearingTo(const GeoPoint(-1.0, 0.0)), closeTo(180, 1e-6));
      expect(origin.bearingTo(const GeoPoint(0.0, -1.0)), closeTo(270, 1e-6));
    });

    test('supports value equality and hashCode', () {
      const a = GeoPoint(41.0082, 28.9784);
      const b = GeoPoint(41.0082, 28.9784);
      const c = GeoPoint(41.0082, 29.0);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });
}
