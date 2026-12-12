import 'package:geolocator/geolocator.dart';
import '../models/place.dart';

/// Gets the phone's GPS position to set the starting location.
/// Reverse-geocoding to a readable name is left to the weather provider's
/// fallback; here we only need coordinates.
class LocationService {
  /// Returns the device position, or null if permission/service is unavailable.
  Future<Position?> currentPosition() async {
    final serviceOn = await Geolocator.isLocationServiceEnabled();
    if (!serviceOn) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } catch (_) {
      // Fall back to the last known position if a fresh fix times out.
      return Geolocator.getLastKnownPosition();
    }
  }

  /// A coordinate-only [Place] (name filled later or shown as "My location").
  Place placeFromPosition(Position pos, {String name = 'My location', String country = ''}) {
    return Place(
      name: name,
      country: country,
      latitude: pos.latitude,
      longitude: pos.longitude,
    );
  }
}
