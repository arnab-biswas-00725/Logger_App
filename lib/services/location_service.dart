import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';

class LocationService {
  Future<Map<String, dynamic>> collect() async {
    try {
      final status = await Permission.location.request();
      if (!status.isGranted) {
        return {'error': 'Location permission denied', 'status': status.toString()};
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'altitude': position.altitude,
        'altitudeAccuracy': position.altitudeAccuracy,
        'heading': position.heading,
        'headingAccuracy': position.headingAccuracy,
        'speed': position.speed,
        'speedAccuracy': position.speedAccuracy,
        'timestamp': position.timestamp.toIso8601String(),
      };
    } catch (e) {
      debugPrint('[LocationService] Error: $e');
      return {'error': e.toString()};
    }
  }
}
