import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static const double fallbackLatitude = 10.7867;
  static const double fallbackLongitude = 76.6548;
  static const String fallbackCity = 'Palakkad';
  static const String fallbackState = 'Kerala';

  Future<LocationData> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled().timeout(
        const Duration(seconds: 3),
        onTimeout: () => false,
      );
      if (!serviceEnabled) {
        print('[Location] Service not enabled, using fallback');
        return _getFallbackLocation();
      }

      LocationPermission permission = await Geolocator.checkPermission().timeout(
        const Duration(seconds: 3),
        onTimeout: () => LocationPermission.denied,
      );
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission().timeout(
          const Duration(seconds: 5),
          onTimeout: () => LocationPermission.denied,
        );
        if (permission == LocationPermission.denied) {
          print('[Location] Permission denied, using fallback');
          return _getFallbackLocation();
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('[Location] Permission denied forever, using fallback');
        return _getFallbackLocation();
      }

      print('[Location] Getting position...');
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      String city = fallbackCity;
      String state = fallbackState;

      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        ).timeout(
          const Duration(seconds: 5),
          onTimeout: () => [],
        );
        if (placemarks.isNotEmpty) {
          city = placemarks[0].locality ?? fallbackCity;
          state = placemarks[0].administrativeArea ?? fallbackState;
        }
      } catch (e) {
        // Use fallback city and state if geocoding fails
      }

      return LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        city: city,
        state: state,
      );
    } catch (e) {
      return _getFallbackLocation();
    }
  }

  LocationData _getFallbackLocation() {
    return const LocationData(
      latitude: fallbackLatitude,
      longitude: fallbackLongitude,
      city: fallbackCity,
      state: fallbackState,
    );
  }
}

class LocationData {
  final double latitude;
  final double longitude;
  final String city;
  final String state;

  const LocationData({
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.state,
  });
}
