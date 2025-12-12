import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LocationService {
  // Kalmeshwar APMC Market coordinates
  static const double apmcLatitude = 21.2400895;
  static const double apmcLongitude = 78.9009647;
  static final LatLng apmcLocation = LatLng(apmcLatitude, apmcLongitude);

  /// Check if location services are enabled
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Request location permission with detailed feedback
  static Future<LocationPermission> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission;
  }

  /// Get current position with high accuracy
  static Future<Position?> getCurrentPosition() async {
    try {
      bool serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled');
      }

      LocationPermission permission = await requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission denied');
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('Error getting current position: $e');
      return null;
    }
  }

  /// Get last known position (faster but less accurate)
  static Future<Position?> getLastKnownPosition() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      print('Error getting last known position: $e');
      return null;
    }
  }

  /// Calculate distance to APMC Market using Haversine formula
  static double calculateDistanceToAPMC(double latitude, double longitude) {
    const Distance distance = Distance();
    final km = distance.as(
      LengthUnit.Kilometer,
      LatLng(latitude, longitude),
      apmcLocation,
    );
    return km;
  }

  /// Get distance from current location to APMC Market
  static Future<double?> getDistanceFromCurrentLocation() async {
    Position? position = await getCurrentPosition();
    if (position != null) {
      return calculateDistanceToAPMC(position.latitude, position.longitude);
    }
    return null;
  }

  /// Fallback: Get approximate location from IP (less accurate)
  static Future<Map<String, dynamic>?> getLocationFromIP() async {
    try {
      final response = await http.get(Uri.parse('http://ip-api.com/json/'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return {
            'latitude': data['lat'],
            'longitude': data['lon'],
            'city': data['city'],
            'region': data['regionName'],
            'country': data['country'],
          };
        }
      }
      return null;
    } catch (e) {
      print('Error getting location from IP: $e');
      return null;
    }
  }

  /// Get location details with multiple fallback options
  static Future<Map<String, dynamic>> getLocationWithFallback() async {
    // Try GPS first
    Position? position = await getCurrentPosition();
    if (position != null) {
      double distance = calculateDistanceToAPMC(position.latitude, position.longitude);
      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'distanceToAPMC': distance,
        'source': 'GPS',
        'timestamp': position.timestamp,
      };
    }

    // Fallback to last known position
    position = await getLastKnownPosition();
    if (position != null) {
      double distance = calculateDistanceToAPMC(position.latitude, position.longitude);
      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'distanceToAPMC': distance,
        'source': 'Last Known',
        'timestamp': position.timestamp,
      };
    }

    // Fallback to IP-based location (approximate)
    Map<String, dynamic>? ipLocation = await getLocationFromIP();
    if (ipLocation != null) {
      double distance = calculateDistanceToAPMC(
        ipLocation['latitude'],
        ipLocation['longitude'],
      );
      return {
        'latitude': ipLocation['latitude'],
        'longitude': ipLocation['longitude'],
        'distanceToAPMC': distance,
        'source': 'IP Approximate',
        'city': ipLocation['city'],
        'region': ipLocation['region'],
        'country': ipLocation['country'],
      };
    }

    // All methods failed
    return {
      'error': 'Unable to determine location',
      'source': 'Failed',
    };
  }

  /// Get location status information
  static Future<Map<String, dynamic>> getLocationStatus() async {
    bool serviceEnabled = await isLocationServiceEnabled();
    LocationPermission permission = await Geolocator.checkPermission();

    return {
      'serviceEnabled': serviceEnabled,
      'permission': permission.toString(),
      'permissionGranted': permission == LocationPermission.always ||
                          permission == LocationPermission.whileInUse,
    };
  }

  /// Format distance for display
  static String formatDistance(double? distance) {
    if (distance == null) return 'N/A';
    if (distance < 1) {
      return '${(distance * 1000).round()} meters';
    }
    return '${distance.toStringAsFixed(2)} KM';
  }

  /// Get bearing/direction to APMC Market
  static double getBearingToAPMC(double userLat, double userLon) {
    const Distance distance = Distance();
    return distance.bearing(
      LatLng(userLat, userLon),
      apmcLocation,
    );
  }

  /// Get direction name from bearing
  static String getDirectionFromBearing(double bearing) {
    const directions = ['North', 'North-East', 'East', 'South-East',
                       'South', 'South-West', 'West', 'North-West'];
    int index = ((bearing + 22.5) / 45).round() % 8;
    return directions[index];
  }
}