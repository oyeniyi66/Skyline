import 'weather_code.dart';

/// Helpers for safe JSON reading.
double _d(dynamic v) => (v is num) ? v.toDouble() : 0.0;
int _i(dynamic v) => (v is num) ? v.toInt() : 0;

/// A single hour in the forecast.
class HourPoint {
  const HourPoint({
    required this.time,
    required this.temp,
    required this.code,
    required this.precipProb,
    required this.uv,
    this.isDay = true,
  });

  final DateTime time;
  final double temp; // °C
  final int code;
  final int precipProb; // %
  final double uv;
  final bool isDay; // false between sunset and sunrise

  WeatherCondition get condition => WeatherCondition.fromCode(code);
}

/// A single day in the forecast.
class DayPoint {
  const DayPoint({
    required this.date,
    required this.code,
    required this.tempMax,
    required this.tempMin,
    required this.precipProb,
    required this.uvMax,
    this.sunrise,
    this.sunset,
  });

  final DateTime date;
  final int code;
  final double tempMax; // °C
  final double tempMin; // °C
  final int precipProb; // %
  final double uvMax;
  final DateTime? sunrise;
  final DateTime? sunset;

  WeatherCondition get condition => WeatherCondition.fromCode(code);
}

/// Current conditions plus everything the Now / Air screens need right now.
class CurrentWeather {
  const CurrentWeather({
    required this.time,
    required this.temp,
    required this.feelsLike,
    required this.code,
    required this.isDay,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.pressure,
    required this.uv,
    required this.visibility,
    required this.dewPoint,
  });

  final DateTime time;
  final double temp; // °C
  final double feelsLike; // °C
  final int code;
  final bool isDay;
  final int humidity; // %
  final double windSpeed; // km/h
  final int windDirection; // degrees
  final double pressure; // hPa
  final double uv;
  final double visibility; // metres
  final double dewPoint; // °C

  WeatherCondition get condition => WeatherCondition.fromCode(code);

  /// Compass direction, e.g. "NE".
  String get windCompass {
    const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return dirs[((windDirection % 360) / 45).round() % 8];
  }

  int get uvIndex => uv.round();

  /// UV level label.
  String get uvLevel => uvLabel(uv);
}

/// Shared UV level labelling so the Now and Air screens agree.
String uvLabel(double uv) {
  if (uv < 3) return 'Low';
  if (uv < 6) return 'Moderate';
  if (uv < 8) return 'High';
  if (uv < 11) return 'Very high';
  return 'Extreme';
}

/// The full forecast bundle for one place.
class WeatherData {
  const WeatherData({
    required this.current,
    required this.hours,
    required this.days,
  });

  final CurrentWeather current;
  final List<HourPoint> hours;
  final List<DayPoint> days;

  /// Today's high/low from the first daily entry.
  DayPoint get today => days.first;

  /// The next [count] hours starting from now.
  List<HourPoint> nextHours(int count) {
    final now = current.time;
    final upcoming = hours.where((h) => !h.time.isBefore(_truncate(now))).toList();
    final list = upcoming.isEmpty ? hours : upcoming;
    return list.take(count).toList();
  }

  static DateTime _truncate(DateTime t) => DateTime(t.year, t.month, t.day, t.hour);

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final cur = (json['current'] ?? {}) as Map<String, dynamic>;
    final hourly = (json['hourly'] ?? {}) as Map<String, dynamic>;
    final daily = (json['daily'] ?? {}) as Map<String, dynamic>;

    final curTime = DateTime.tryParse(cur['time']?.toString() ?? '') ?? DateTime.now();

    // Build hourly list.
    final times = (hourly['time'] as List?) ?? const [];
    final temps = (hourly['temperature_2m'] as List?) ?? const [];
    final codes = (hourly['weather_code'] as List?) ?? const [];
    final precip = (hourly['precipitation_probability'] as List?) ?? const [];
    final uvs = (hourly['uv_index'] as List?) ?? const [];
    final isDayList = (hourly['is_day'] as List?) ?? const [];
    final vis = (hourly['visibility'] as List?) ?? const [];
    final dew = (hourly['dew_point_2m'] as List?) ?? const [];

    final hours = <HourPoint>[];
    for (var k = 0; k < times.length; k++) {
      hours.add(HourPoint(
        time: DateTime.tryParse(times[k].toString()) ?? curTime,
        temp: _d(k < temps.length ? temps[k] : null),
        code: _i(k < codes.length ? codes[k] : null),
        precipProb: _i(k < precip.length ? precip[k] : null),
        uv: _d(k < uvs.length ? uvs[k] : null),
        isDay: (k < isDayList.length) ? (_i(isDayList[k]) == 1) : true,
      ));
    }

    // Find the index of the current hour, to read current UV / visibility / dew point.
    final truncated = _truncate(curTime);
    var nowIdx = hours.indexWhere((h) => h.time == truncated);
    if (nowIdx < 0) nowIdx = 0;

    double atNow(List list) =>
        (nowIdx < list.length) ? _d(list[nowIdx]) : 0.0;

    // Build daily list.
    final dTimes = (daily['time'] as List?) ?? const [];
    final dCodes = (daily['weather_code'] as List?) ?? const [];
    final dMax = (daily['temperature_2m_max'] as List?) ?? const [];
    final dMin = (daily['temperature_2m_min'] as List?) ?? const [];
    final dPrecip = (daily['precipitation_probability_max'] as List?) ?? const [];
    final dUv = (daily['uv_index_max'] as List?) ?? const [];
    final dSunrise = (daily['sunrise'] as List?) ?? const [];
    final dSunset = (daily['sunset'] as List?) ?? const [];

    final days = <DayPoint>[];
    for (var k = 0; k < dTimes.length; k++) {
      days.add(DayPoint(
        date: DateTime.tryParse(dTimes[k].toString()) ?? curTime,
        code: _i(k < dCodes.length ? dCodes[k] : null),
        tempMax: _d(k < dMax.length ? dMax[k] : null),
        tempMin: _d(k < dMin.length ? dMin[k] : null),
        precipProb: _i(k < dPrecip.length ? dPrecip[k] : null),
        uvMax: _d(k < dUv.length ? dUv[k] : null),
        sunrise: k < dSunrise.length ? DateTime.tryParse(dSunrise[k].toString()) : null,
        sunset: k < dSunset.length ? DateTime.tryParse(dSunset[k].toString()) : null,
      ));
    }

    final current = CurrentWeather(
      time: curTime,
      temp: _d(cur['temperature_2m']),
      feelsLike: _d(cur['apparent_temperature']),
      code: _i(cur['weather_code']),
      isDay: _i(cur['is_day']) == 1,
      humidity: _i(cur['relative_humidity_2m']),
      windSpeed: _d(cur['wind_speed_10m']),
      windDirection: _i(cur['wind_direction_10m']),
      pressure: _d(cur['pressure_msl']),
      uv: atNow(uvs),
      visibility: atNow(vis),
      dewPoint: atNow(dew),
    );

    return WeatherData(current: current, hours: hours, days: days);
  }
}
