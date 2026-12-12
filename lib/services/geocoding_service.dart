import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/place.dart';
import 'api_exception.dart';

/// Turns a typed city or country into a list of places (lat/lon/country).
/// Uses Open-Meteo geocoding — free, no API key.
class GeocodingService {
  GeocodingService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _base = 'https://geocoding-api.open-meteo.com/v1/search';

  Future<List<Place>> search(String query, {int count = 10}) async {
    final text = query.trim();
    if (text.isEmpty) return [];

    final uri = Uri.parse('$_base?name=${Uri.encodeQueryComponent(text)}'
        '&count=$count&language=en&format=json');

    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) throw ApiException.server;

      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final results = (body['results'] as List?) ?? const [];
      return results
          .whereType<Map<String, dynamic>>()
          .map(Place.fromGeocoding)
          .toList();
    } on SocketException {
      throw ApiException.offline;
    } on HttpException {
      throw ApiException.offline;
    } on FormatException {
      throw ApiException.server;
    }
  }

  /// Turns GPS coordinates into a readable place (the town/city you're in).
  /// Uses BigDataCloud's keyless reverse-geocode endpoint. Returns null if it
  /// can't resolve a name, so callers can fall back to "My location".
  Future<Place?> reverse(double latitude, double longitude) async {
    final uri = Uri.parse(
      'https://api.bigdatacloud.net/data/reverse-geocode-client'
      '?latitude=$latitude&longitude=$longitude&localityLanguage=en',
    );
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;

      final m = jsonDecode(res.body) as Map<String, dynamic>;
      // Prefer the most specific readable name available.
      final name = _firstNonEmpty([
        m['city'],
        m['locality'],
        m['principalSubdivision'],
      ]);
      if (name == null) return null;

      return Place(
        name: name,
        country: (m['countryName'] ?? '').toString(),
        admin1: m['principalSubdivision']?.toString(),
        countryCode: m['countryCode']?.toString(),
        latitude: latitude,
        longitude: longitude,
      );
    } catch (_) {
      return null;
    }
  }

  static String? _firstNonEmpty(List<dynamic> values) {
    for (final v in values) {
      final s = (v ?? '').toString().trim();
      if (s.isNotEmpty) return s;
    }
    return null;
  }
}
