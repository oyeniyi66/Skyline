import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/air_quality.dart';
import '../models/place.dart';
import '../models/weather.dart';
import '../models/weather_code.dart';
import '../services/air_quality_service.dart';
import '../services/api_exception.dart';
import '../services/geocoding_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../services/weather_service.dart';

enum LoadStatus { idle, loading, ready, error }

/// Owns the current place and its weather + air quality.
/// Drives the Now, 7 days and Air & UV screens.
class WeatherProvider extends ChangeNotifier {
  WeatherProvider({
    required WeatherService weather,
    required AirQualityService air,
    required LocationService location,
    required GeocodingService geocoding,
    required StorageService storage,
    NotificationService? notifications,
  })  : _weather = weather,
        _air = air,
        _location = location,
        _geocoding = geocoding,
        _storage = storage,
        _notifications = notifications;

  final WeatherService _weather;
  final AirQualityService _air;
  final LocationService _location;
  final GeocodingService _geocoding;
  final StorageService _storage;
  final NotificationService? _notifications;

  Place? _place;
  WeatherData? _data;
  AirQuality? _air_;
  LoadStatus _status = LoadStatus.idle;
  String? _error;
  bool _offline = false;

  Place? get place => _place;
  WeatherData? get data => _data;
  AirQuality? get airQuality => _air_;
  LoadStatus get status => _status;
  String? get error => _error;
  bool get isOffline => _offline;

  /// A sensible default so the app always has something to show.
  static const _fallback = Place(
    name: 'Ilorin',
    country: 'Nigeria',
    latitude: 8.4966,
    longitude: 4.5421,
  );

  /// Load the last saved place immediately, else a sensible fallback, so the
  /// screen always shows weather fast. GPS is then tried quietly in the
  /// background and never blocks the UI (important on web, where the location
  /// permission prompt can hang indefinitely).
  Future<void> init() async {
    final saved = _storage.lastPlace;
    await load(saved ?? _fallback);

    // Only try to upgrade to GPS when the user hasn't picked a place before.
    if (saved == null) {
      _tryUpgradeToGps();
    }
  }

  Future<void> _tryUpgradeToGps() async {
    try {
      final pos = await _location
          .currentPosition()
          .timeout(const Duration(seconds: 10));
      if (pos != null) {
        await load(await _resolvePlace(pos));
      }
    } catch (_) {
      // Keep the fallback; GPS is optional.
    }
  }

  /// Turn a raw GPS fix into a named place by reverse-geocoding it, so the UI
  /// shows the actual town/area instead of the generic "My location".
  Future<Place> _resolvePlace(Position pos) async {
    try {
      final named = await _geocoding
          .reverse(pos.latitude, pos.longitude)
          .timeout(const Duration(seconds: 10));
      if (named != null) return named;
    } catch (_) {/* fall through */}
    return _location.placeFromPosition(pos);
  }

  /// Make [place] the current place and fetch its weather + air quality.
  Future<void> load(Place place) async {
    _place = place;
    _status = LoadStatus.loading;
    _error = null;
    _offline = false;
    notifyListeners();

    try {
      final data = await _weather.fetch(place);
      _data = data;
      // Air quality is non-critical: never let it fail the screen.
      try {
        _air_ = await _air.fetch(place);
      } catch (_) {
        _air_ = null;
      }
      _status = LoadStatus.ready;
      await _storage.setLastPlace(place);
      _maybeMorningBrief();
    } on ApiException catch (e) {
      _error = e.message;
      _offline = e.isOffline;
      _status = LoadStatus.error;
    } catch (_) {
      _error = ApiException.server.message;
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_place != null) await load(_place!);
  }

  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Greet the user once each morning (05:00–11:59) with a live weather line.
  /// Shown on first app open of the day — reliable and in correct local time.
  void _maybeMorningBrief() {
    final notif = _notifications;
    final data = _data;
    final place = _place;
    if (notif == null || data == null || place == null) return;

    final now = DateTime.now();
    if (now.hour < 5 || now.hour >= 12) return;

    final todayKey = _dayKey(now);
    if (_storage.lastBriefDate == todayKey) return;
    _storage.setLastBriefDate(todayKey);

    final c = data.current;
    final cond = WeatherCondition.fromCode(c.code).label.toLowerCase();
    final temp = c.temp.round();
    notif.morningBrief(
      "It's $temp° and $cond in ${place.name} right now. "
      "Fresh day ahead, so let's go chase that step goal.",
    );
  }

  /// Explicitly use the device GPS as the current place.
  /// Returns true if a position was obtained and loaded.
  Future<bool> loadFromGps() async {
    try {
      final pos = await _location
          .currentPosition()
          .timeout(const Duration(seconds: 12));
      if (pos != null) {
        await load(await _resolvePlace(pos));
        return true;
      }
    } catch (_) {}
    return false;
  }
}
