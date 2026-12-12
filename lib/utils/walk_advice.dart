import '../models/weather.dart';
import 'format.dart';

/// Result of the "best time to walk" search.
class WalkWindow {
  const WalkWindow({
    required this.start,
    required this.end,
    required this.temp,
    required this.uv,
    required this.rain,
  });

  final DateTime start;
  final DateTime end;
  final double temp; // °C
  final double uv;
  final int rain; // precip probability %

  bool get noRain => rain < 20;
}

/// A short "rain-dodge" line from the next few hours of precipitation.
/// e.g. "Dry for the next few hours — good to walk." or
/// "Rain likely from 3 PM — walk soon." or "Raining now, clearing by 5 PM."
String rainOutlook(List<HourPoint> hours, DateTime now, {bool clock24h = false}) {
  const wet = 50; // precip probability % we treat as "rain likely"
  final soon = hours
      .where((h) => !h.time.isBefore(_hour(now)))
      .take(7)
      .toList();
  if (soon.isEmpty) return 'No hourly data right now.';

  final rainingNow = soon.first.precipProb >= wet;
  if (rainingNow) {
    final dry = soon.firstWhere(
      (h) => h.precipProb < wet,
      orElse: () => soon.last,
    );
    if (dry.precipProb < wet) {
      return 'Raining now, clearing around ${formatHour(dry.time, clock24h: clock24h)}.';
    }
    return 'Rain likely for the next few hours.';
  }

  final nextWet = soon.firstWhere(
    (h) => h.precipProb >= wet,
    orElse: () => soon.first,
  );
  if (nextWet.precipProb >= wet) {
    return 'Dry now, but rain likely from ${formatHour(nextWet.time, clock24h: clock24h)}. Walk soon.';
  }
  return 'Dry for the next few hours, a good time to walk.';
}

DateTime _hour(DateTime t) => DateTime(t.year, t.month, t.day, t.hour);

/// Picks the most comfortable upcoming hour today to walk, scoring by:
/// comfortable temperature (~22°C ideal), low UV, and low rain chance.
/// Returns null if there are no suitable upcoming daytime hours.
WalkWindow? bestWalkWindow(List<HourPoint> hours, DateTime now) {
  // Consider upcoming hours within the rest of today, daytime-ish (6:00–20:00).
  final candidates = hours.where((h) {
    final sameDay = h.time.year == now.year &&
        h.time.month == now.month &&
        h.time.day == now.day;
    return sameDay && !h.time.isBefore(now) && h.time.hour >= 6 && h.time.hour <= 20;
  }).toList();

  if (candidates.isEmpty) return null;

  double score(HourPoint h) {
    // Lower is better. Distance from 22°C, plus UV and rain penalties.
    final tempPenalty = (h.temp - 22).abs();
    final uvPenalty = h.uv * 1.5;
    final rainPenalty = h.precipProb * 0.25;
    return tempPenalty + uvPenalty + rainPenalty;
  }

  candidates.sort((a, b) => score(a).compareTo(score(b)));
  final best = candidates.first;

  return WalkWindow(
    start: best.time,
    end: best.time.add(const Duration(hours: 1)),
    temp: best.temp,
    uv: best.uv,
    rain: best.precipProb,
  );
}
