import 'dart:math' as math;

/// A WGS-84 latitude/longitude pair in decimal degrees.
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  static const double _earthRadiusMeters = 6371008.8;
  static const double _degreesToRadians = math.pi / 180.0;

  /// Great-circle distance to [other] in metres (haversine formula).
  double distanceTo(GeoPoint other) {
    final dLat = (other.latitude - latitude) * _degreesToRadians;
    final dLon = (other.longitude - longitude) * _degreesToRadians;
    final lat1 = latitude * _degreesToRadians;
    final lat2 = other.latitude * _degreesToRadians;

    final sinLat = math.sin(dLat / 2);
    final sinLon = math.sin(dLon / 2);
    final a =
        (sinLat * sinLat + math.cos(lat1) * math.cos(lat2) * sinLon * sinLon)
            .clamp(0.0, 1.0);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusMeters * c;
  }

  /// Bearing to [other] in degrees clockwise from true north, in `[0, 360)`.
  double bearingTo(GeoPoint other) {
    final lat1 = latitude * _degreesToRadians;
    final lat2 = other.latitude * _degreesToRadians;
    final dLon = (other.longitude - longitude) * _degreesToRadians;

    final y = math.sin(dLon) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    final degrees = math.atan2(y, x) / _degreesToRadians;
    return (degrees + 360) % 360;
  }

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPoint($latitude, $longitude)';
}
