import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';

import '../models/hotel.dart';

enum LocationStatus {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
}

class LocationResult {
  const LocationResult({
    required this.status,
    this.latitude,
    this.longitude,
  });

  final LocationStatus status;
  final double? latitude;
  final double? longitude;

  bool get isGranted =>
      status == LocationStatus.granted && latitude != null && longitude != null;
}

class NearestHotelResult {
  const NearestHotelResult({
    required this.hotel,
    required this.distanceKm,
  });

  final Hotel hotel;
  final double distanceKm;
}

/// Computes great-circle distance in kilometres using the Haversine formula.
double haversineDistanceKm(
  double lat1,
  double lng1,
  double lat2,
  double lng2,
) {
  const earthRadiusKm = 6371.0;
  final dLat = _toRadians(lat2 - lat1);
  final dLng = _toRadians(lng2 - lng1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_toRadians(lat1)) *
          math.cos(_toRadians(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadiusKm * c;
}

double _toRadians(double degrees) => degrees * math.pi / 180.0;

NearestHotelResult? findNearestHotel(
  double userLat,
  double userLng,
  List<Hotel> hotels,
) {
  if (hotels.isEmpty) return null;
  Hotel closest = hotels.first;
  double minDistance = haversineDistanceKm(
    userLat,
    userLng,
    closest.latitude,
    closest.longitude,
  );
  for (final hotel in hotels.skip(1)) {
    final distance = haversineDistanceKm(
      userLat,
      userLng,
      hotel.latitude,
      hotel.longitude,
    );
    if (distance < minDistance) {
      minDistance = distance;
      closest = hotel;
    }
  }
  return NearestHotelResult(hotel: closest, distanceKm: minDistance);
}

abstract class LocationService {
  Future<LocationResult> getCurrentLocation();
}

class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationResult> getCurrentLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      return const LocationResult(status: LocationStatus.serviceDisabled);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return const LocationResult(status: LocationStatus.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult(status: LocationStatus.deniedForever);
    }
    final position = await Geolocator.getCurrentPosition();
    return LocationResult(
      status: LocationStatus.granted,
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}
