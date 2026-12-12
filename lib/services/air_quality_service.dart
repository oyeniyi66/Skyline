import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/air_quality.dart';
import '../models/place.dart';
import 'api_exception.dart';

/// Fetches air quality (US AQI and particulates) for a place.
/// Uses Open-Meteo's separate air-quality endpoint — free, no API key.
class AirQualityService {
  AirQualityService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _base = 'https://air-quality-api.open-meteo.com/v1/air-quality';

  Future<AirQuality> fetch(Place place) async {
    final uri = Uri.parse(_base).replace(queryParameters: {
      'latitude': place.latitude.toString(),
      'longitude': place.longitude.toString(),
      'timezone': 'auto',
      'current': ['us_aqi', 'pm2_5', 'pm10'].join(','),
    });

    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) throw ApiException.server;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return AirQuality.fromJson(body);
    } on SocketException {
      throw ApiException.offline;
    } on HttpException {
      throw ApiException.offline;
    } on FormatException {
      throw ApiException.server;
    }
  }
}
