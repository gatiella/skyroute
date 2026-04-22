import 'package:latlong2/latlong.dart';

class Airport {
  final String code;
  final String name;
  final String city;
  final String country;
  final double lat;
  final double lon;

  const Airport({
    required this.code,
    required this.name,
    required this.city,
    required this.country,
    required this.lat,
    required this.lon,
  });

  LatLng get latLng => LatLng(lat, lon);

  @override
  String toString() => '$code — $city, $country';
}

class CityLabel {
  final String name;
  final String country;
  final double lat;
  final double lon;

  const CityLabel({
    required this.name,
    required this.country,
    required this.lat,
    required this.lon,
  });

  LatLng get latLng => LatLng(lat, lon);
}
