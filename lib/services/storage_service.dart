import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/place.dart';

/// Thin wrapper over shared_preferences for everything we persist:
/// recent searches, the last location, the daily step goal, the °C/°F unit,
/// and the rolling weekly step history.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // --- Keys ---
  static const _kRecents = 'recents';
  static const _kLastPlace = 'last_place';
  static const _kStepGoal = 'step_goal';
  static const _kUnitFahrenheit = 'unit_fahrenheit';
  static const _kUseMiles = 'unit_miles';
  static const _kClock24h = 'clock_24h';
  static const _kHeightCm = 'height_cm';
  static const _kWeightKg = 'weight_kg';
  static const _kStepHistory = 'step_history'; // { "2024-06-01": 7240, ... }
  static const _kStepBaseline = 'step_baseline'; // { "date": ..., "value": ... }
  static const _kLastGoalDate = 'last_goal_date'; // goal celebrated on this day
  static const _kLastHalfDate = 'last_half_date'; // halfway nudge sent this day
  static const _kLastBriefDate = 'last_brief_date'; // morning brief shown

  // --- Recents ---
  List<Place> get recents {
    final raw = _prefs.getStringList(_kRecents) ?? const [];
    return raw
        .map((s) {
          try {
            return Place.fromJson(jsonDecode(s) as Map<String, dynamic>);
          } catch (_) {
            return null;
          }
        })
        .whereType<Place>()
        .toList();
  }

  Future<void> addRecent(Place place, {int max = 8}) async {
    final list = recents.where((p) => p != place).toList()..insert(0, place);
    final trimmed = list.take(max).toList();
    await _prefs.setStringList(
      _kRecents,
      trimmed.map((p) => jsonEncode(p.toJson())).toList(),
    );
  }

  Future<void> clearRecents() => _prefs.remove(_kRecents);

  // --- Last place ---
  Place? get lastPlace {
    final s = _prefs.getString(_kLastPlace);
    if (s == null) return null;
    try {
      return Place.fromJson(jsonDecode(s) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> setLastPlace(Place place) =>
      _prefs.setString(_kLastPlace, jsonEncode(place.toJson()));

  // --- Step goal ---
  int get stepGoal => _prefs.getInt(_kStepGoal) ?? 7000;
  Future<void> setStepGoal(int goal) => _prefs.setInt(_kStepGoal, goal);

  // One-time migration: move anyone still on the old 10,000 default to 7,000.
  bool get didMigrateGoal => _prefs.getBool('goal_migrated_7k') ?? false;
  Future<void> migrateGoalTo7k() async {
    if (didMigrateGoal) return;
    if ((_prefs.getInt(_kStepGoal) ?? 7000) == 10000) {
      await _prefs.setInt(_kStepGoal, 7000);
    }
    await _prefs.setBool('goal_migrated_7k', true);
  }

  // --- Temperature unit ---
  bool get useFahrenheit => _prefs.getBool(_kUnitFahrenheit) ?? false;
  Future<void> setUseFahrenheit(bool v) => _prefs.setBool(_kUnitFahrenheit, v);

  // --- Distance unit (km / miles) ---
  bool get useMiles => _prefs.getBool(_kUseMiles) ?? false;
  Future<void> setUseMiles(bool v) => _prefs.setBool(_kUseMiles, v);

  // --- Clock (12h / 24h) ---
  bool get clock24h => _prefs.getBool(_kClock24h) ?? false;
  Future<void> setClock24h(bool v) => _prefs.setBool(_kClock24h, v);

  // --- Body stats (for accurate distance & calories) ---
  double get heightCm => _prefs.getDouble(_kHeightCm) ?? 170;
  Future<void> setHeightCm(double v) => _prefs.setDouble(_kHeightCm, v);

  double get weightKg => _prefs.getDouble(_kWeightKg) ?? 70;
  Future<void> setWeightKg(double v) => _prefs.setDouble(_kWeightKg, v);

  // --- Step baseline (cumulative sensor value at the day's start) ---
  ({String date, int value})? get stepBaseline {
    final s = _prefs.getString(_kStepBaseline);
    if (s == null) return null;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      return (date: m['date'] as String, value: (m['value'] as num).toInt());
    } catch (_) {
      return null;
    }
  }

  Future<void> setStepBaseline(String date, int value) => _prefs.setString(
      _kStepBaseline, jsonEncode({'date': date, 'value': value}));

  // --- Weekly step history ---
  Map<String, int> get stepHistory {
    final s = _prefs.getString(_kStepHistory);
    if (s == null) return {};
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      return m.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  // --- Notification "once per day" guards ---
  String? get lastGoalDate => _prefs.getString(_kLastGoalDate);
  Future<void> setLastGoalDate(String d) => _prefs.setString(_kLastGoalDate, d);

  String? get lastHalfDate => _prefs.getString(_kLastHalfDate);
  Future<void> setLastHalfDate(String d) => _prefs.setString(_kLastHalfDate, d);

  String? get lastBriefDate => _prefs.getString(_kLastBriefDate);
  Future<void> setLastBriefDate(String d) =>
      _prefs.setString(_kLastBriefDate, d);

  Future<void> setStepsForDay(String date, int steps) async {
    final history = stepHistory;
    history[date] = steps;
    // Keep only the last ~14 days.
    final keys = history.keys.toList()..sort();
    while (keys.length > 14) {
      history.remove(keys.removeAt(0));
    }
    await _prefs.setString(_kStepHistory, jsonEncode(history));
  }
}
