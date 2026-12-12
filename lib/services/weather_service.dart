import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/place.dart';
import '../models/weather.dart';
import 'api_exception.dart';

/// Fetches the full forecast (current, hourly, daily) for a place.
/// Uses Open-Meteo forecast — free, no API key. Metric units, local timezone.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _base = 'https://api.open-meteo.com/v1/forecast';

  Future<WeatherData> fetch(Place place) async {
    final uri = Uri.parse(_base).replace(queryParameters: {
      'latitude': place.latitude.toString(),
      'longitude': place.longitude.toString(),
      'timezone': 'auto',
      'forecast_days': '7',
      'current': [
        'temperature_2m',
        'apparent_temperature',
        'relative_humidity_2m',
        'weather_code',
        'is_day',
        'wind_speed_10m',
        'wind_direction_10m',
        'pressure_msl',
      ].join(','),
      'hourly': [
        'temperature_2m',
        'weather_code',
        'precipitation_probability',
        'uv_index',
        'is_day',
        'visibility',
        'dew_point_2m',
      ].join(','),
      'daily': [
        'weather_code',
        'temperature_2m_max',
        'temperature_2m_min',
        'precipitation_probability_max',
        'uv_index_max',
        'sunrise',
        'sunset',
      ].join(','),
    });

    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) throw ApiException.server;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return WeatherData.fromJson(body);
    } on SocketException {
      throw ApiException.offline;
    } on HttpException {
      throw ApiException.offline;
    } on FormatException {
      throw ApiException.server;
    }
  }

  /// A minimal current-only fetch used by Search rows: current temp (°C) and
  /// weather code. Returns null on any failure so one bad city never breaks
  /// the whole list.
  Future<({double temp, int code})?> fetchBrief(Place place) async {
    final uri = Uri.parse(_base).replace(queryParameters: {
      'latitude': place.latitude.toString(),
      'longitude': place.longitude.toString(),
      'current': 'temperature_2m,weather_code',
    });
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final cur = (body['current'] ?? {}) as Map<String, dynamic>;
      final t = cur['temperature_2m'];
      final c = cur['weather_code'];
      if (t is! num) return null;
      return (temp: t.toDouble(), code: (c is num) ? c.toInt() : 0);
    } catch (_) {
      return null;
    }
  }
}
