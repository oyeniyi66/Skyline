import '../models/place.dart';

/// A curated set of well-known cities shown on the Search screen so it never
/// looks empty. Coordinates are baked in, so tapping opens instantly.
const List<Place> kPopularPlaces = [
  Place(name: 'Lagos', country: 'Nigeria', latitude: 6.4541, longitude: 3.3947),
  Place(name: 'Abuja', country: 'Nigeria', latitude: 9.0579, longitude: 7.4951),
  Place(name: 'London', country: 'United Kingdom', latitude: 51.5074, longitude: -0.1278),
  Place(name: 'New York', country: 'United States', latitude: 40.7128, longitude: -74.0060),
  Place(name: 'Tokyo', country: 'Japan', latitude: 35.6762, longitude: 139.6503),
  Place(name: 'Dubai', country: 'United Arab Emirates', latitude: 25.2048, longitude: 55.2708),
  Place(name: 'Paris', country: 'France', latitude: 48.8566, longitude: 2.3522),
  Place(name: 'Nairobi', country: 'Kenya', latitude: -1.2921, longitude: 36.8219),
  Place(name: 'Accra', country: 'Ghana', latitude: 5.6037, longitude: -0.1870),
  Place(name: 'Cairo', country: 'Egypt', latitude: 30.0444, longitude: 31.2357),
];
