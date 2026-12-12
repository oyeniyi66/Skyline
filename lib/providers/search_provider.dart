import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/place.dart';
import '../models/weather_code.dart';
import '../services/api_exception.dart';
import '../services/geocoding_service.dart';
import '../services/storage_service.dart';
import '../services/weather_service.dart';

/// A search result row: a place plus its (optional) current temp and condition.
class SearchResult {
  SearchResult(this.place, {this.tempC, this.code});
  final Place place;
  double? tempC;
  int? code;

  WeatherCondition? get condition =>
      code == null ? null : WeatherCondition.fromCode(code!);
}

enum SearchStatus { idle, loading, ready, empty, error }

/// Drives the Search screen: query -> geocoding -> rows with live temps,
/// plus the persisted "Recent" list.
class SearchProvider extends ChangeNotifier {
  SearchProvider({
    required GeocodingService geocoding,
    required WeatherService weather,
    required StorageService storage,
  })  : _geocoding = geocoding,
        _weather = weather,
        _storage = storage {
    _recents = _storage.recents;
  }

  final GeocodingService _geocoding;
  final WeatherService _weather;
  final StorageService _storage;

  String _query = '';
  List<SearchResult> _results = [];
  List<Place> _recents = [];
  SearchStatus _status = SearchStatus.idle;
  String? _error;
  Timer? _debounce;
  int _searchToken = 0; // guards against out-of-order responses

  String get query => _query;
  List<SearchResult> get results => _results;
  List<Place> get recents => _recents;
  SearchStatus get status => _status;
  String? get error => _error;

  /// Called on every keystroke; debounced so we don't spam the API.
  void onQueryChanged(String text) {
    _query = text;
    _debounce?.cancel();
    if (text.trim().isEmpty) {
      _results = [];
      _status = SearchStatus.idle;
      notifyListeners();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () => search(text));
  }

  Future<void> search(String text) async {
    final token = ++_searchToken;
    _status = SearchStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final places = await _geocoding.search(text);
      if (token != _searchToken) return; // a newer search superseded this one

      if (places.isEmpty) {
        _results = [];
        _status = SearchStatus.empty;
        notifyListeners();
        return;
      }

      _results = places.map((p) => SearchResult(p)).toList();
      _status = SearchStatus.ready;
      notifyListeners();

      // Enrich rows with live temps in parallel; update as they arrive.
      await Future.wait(_results.map((r) async {
        final brief = await _weather.fetchBrief(r.place);
        if (token != _searchToken) return;
        if (brief != null) {
          r.tempC = brief.temp;
          r.code = brief.code;
          notifyListeners();
        }
      }));
    } on ApiException catch (e) {
      if (token != _searchToken) return;
      _error = e.message;
      _status = SearchStatus.error;
      notifyListeners();
    }
  }

  /// Live temp + code for a single place (used to decorate recent rows).
  Future<({double temp, int code})?> briefFor(Place place) =>
      _weather.fetchBrief(place);

  Future<void> remember(Place place) async {
    await _storage.addRecent(place);
    _recents = _storage.recents;
    notifyListeners();
  }

  Future<void> clearRecents() async {
    await _storage.clearRecents();
    _recents = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
