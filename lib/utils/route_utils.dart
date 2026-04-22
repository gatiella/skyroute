import 'dart:math';
import 'package:latlong2/latlong.dart';
import '../models/airport.dart';

class RouteUtils {
  static const Distance _distanceCalc = Distance();

  static double distanceKm(Airport a, Airport b) =>
      _distanceCalc.as(LengthUnit.Kilometer, a.latLng, b.latLng);

  static String formatDistance(double km) {
    if (km >= 1000) {
      return '${(km / 1000).toStringAsFixed(1)}k km';
    }
    return '${km.round()} km';
  }

  static String estimatedFlightTime(double distanceKm) {
    final hours = distanceKm / 900;
    final h = hours.floor();
    final m = ((hours - h) * 60).round();
    return '${h}h ${m}m';
  }

  static String formatCompressedTime(double totalRealHours, double progress) {
    final elapsed = totalRealHours * progress;
    final h = elapsed.floor();
    final m = ((elapsed - h) * 60).floor();
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  static double bearingDegrees(Airport a, Airport b) {
    final lat1 = _toRad(a.lat);
    final lat2 = _toRad(b.lat);
    final dLon = _toRad(b.lon - a.lon);
    final y = sin(dLon) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);
    return (atan2(y, x) * 180 / pi + 360) % 360;
  }

  static String compassDirection(double degrees) {
    const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return dirs[(degrees / 45).round() % 8];
  }

  static List<LatLng> greatCirclePoints(Airport a, Airport b, {int steps = 200}) {
    final points = <LatLng>[];
    for (int i = 0; i <= steps; i++) {
      points.add(_interpolate(a.latLng, b.latLng, i / steps));
    }
    return points;
  }

  static LatLng _interpolate(LatLng a, LatLng b, double t) {
    final lat1 = _toRad(a.latitude);
    final lon1 = _toRad(a.longitude);
    final lat2 = _toRad(b.latitude);
    final lon2 = _toRad(b.longitude);

    final d = 2 * asin(sqrt(
      pow(sin((lat2 - lat1) / 2), 2) +
      cos(lat1) * cos(lat2) * pow(sin((lon2 - lon1) / 2), 2),
    ));

    if (d == 0) return a;

    final A = sin((1 - t) * d) / sin(d);
    final B = sin(t * d) / sin(d);
    final x = A * cos(lat1) * cos(lon1) + B * cos(lat2) * cos(lon2);
    final y = A * cos(lat1) * sin(lon1) + B * cos(lat2) * sin(lon2);
    final z = A * sin(lat1) + B * sin(lat2);

    return LatLng(
      _toDeg(atan2(z, sqrt(x * x + y * y))),
      _toDeg(atan2(y, x)),
    );
  }

  static double _toRad(double d) => d * pi / 180;
  static double _toDeg(double r) => r * 180 / pi;
}
