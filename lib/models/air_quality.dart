/// Air-quality snapshot from Open-Meteo's air-quality endpoint (US AQI).
class AirQuality {
  const AirQuality({
    required this.usAqi,
    required this.pm25,
    required this.pm10,
  });

  final int usAqi;
  final double pm25;
  final double pm10;

  /// US AQI category label.
  String get label {
    if (usAqi <= 50) return 'Good';
    if (usAqi <= 100) return 'Moderate';
    if (usAqi <= 150) return 'Unhealthy (sensitive)';
    if (usAqi <= 200) return 'Unhealthy';
    if (usAqi <= 300) return 'Very unhealthy';
    return 'Hazardous';
  }

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final cur = (json['current'] ?? {}) as Map<String, dynamic>;
    double d(dynamic v) => (v is num) ? v.toDouble() : 0.0;
    return AirQuality(
      usAqi: d(cur['us_aqi']).round(),
      pm25: d(cur['pm2_5']),
      pm10: d(cur['pm10']),
    );
  }
}
