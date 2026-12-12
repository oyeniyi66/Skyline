import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';
import '../services/sound_service.dart';
import '../services/steps_service.dart';
import '../services/storage_service.dart';

enum StepsStatus { idle, loading, ready, denied, unavailable }

/// Owns today's step count and the weekly history. Turns the sensor's
/// cumulative-since-boot value into "today" by subtracting a daily baseline,
/// and persists each day's total so the weekly bar chart can be drawn.
class StepsProvider extends ChangeNotifier {
  StepsProvider({
    required StepsService steps,
    required StorageService storage,
    NotificationService? notifications,
    SoundService? sound,
  })  : _steps = steps,
        _storage = storage,
        _notifications = notifications,
        _sound = sound;

  final StepsService _steps;
  final StorageService _storage;
  final NotificationService? _notifications;
  final SoundService? _sound;

  StreamSubscription<int>? _sub;
  StepsStatus _status = StepsStatus.idle;
  int _today = 0;
  bool _preview = false; // demo data when no sensor (e.g. web/desktop)

  StepsStatus get status => _status;
  bool get isPreview => _preview;
  int get today => _today;

  /// Goal is read live from storage so it stays in sync with Settings.
  int get goal => _storage.stepGoal;

  double get progress => goal == 0 ? 0 : (_today / goal).clamp(0.0, 1.0);
  int get stepsToGo => (goal - _today).clamp(0, goal);

  // Personalized estimates using the user's height (stride) and weight.
  double get distanceKm => _today * _storage.heightCm * 0.415 / 100 / 1000;
  int get calories => (_today * 0.00045 * _storage.weightKg).round();
  int get activeMinutes => (_today / 100).round(); // ~100 steps/min

  /// Consecutive days (ending today) the goal was met. Today still counts as
  /// "alive" until midnight even if not yet reached.
  int get streak {
    if (_preview) return 3;
    final history = _storage.stepHistory;
    final g = goal;
    if (g <= 0) return 0;
    var day = DateTime.now();
    var count = 0;
    for (var i = 0; i < 400; i++) {
      final steps = i == 0 ? _today : (history[_key(day)] ?? 0);
      if (steps >= g) {
        count++;
        day = day.subtract(const Duration(days: 1));
      } else if (i == 0) {
        // Today isn't over — don't break the streak yet.
        day = day.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return count;
  }

  static String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Mon..Sun step totals for the current week (today live, past from storage).
  List<int> get weeklySteps {
    if (_preview) {
      final demo = [8100, 6400, 9200, 7000, 7240, 3100, 5000];
      demo[todayWeekdayIndex] = _today;
      return demo;
    }
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final history = _storage.stepHistory;
    return List.generate(7, (i) {
      final day = DateTime(monday.year, monday.month, monday.day + i);
      final key = _key(day);
      if (_sameDay(day, now)) return _today;
      return history[key] ?? 0;
    });
  }

  int get todayWeekdayIndex => DateTime.now().weekday - 1; // 0 = Mon

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Ask for permission (optional) and start counting steps from the
  /// accelerometer. Resumes from today's persisted total so the count survives
  /// re-opening the app on the same day.
  Future<void> start() async {
    if (_status == StepsStatus.ready || _status == StepsStatus.loading) return;

    _status = StepsStatus.loading;
    notifyListeners();

    // Asking is nice-to-have; the raw accelerometer needs no permission, so we
    // never block counting on the answer.
    await _steps.ensurePermission();

    // Resume today's total.
    final todayKey = _key(DateTime.now());
    _today = _storage.stepHistory[todayKey] ?? 0;

    try {
      await _sub?.cancel();
      _sub = _steps.stepEvents.listen(
        _onStep,
        onError: (_) => _enterPreview(),
      );
      _preview = false;
      _status = StepsStatus.ready;
      notifyListeners();
    } catch (_) {
      // No accelerometer (e.g. web/desktop): fall back to demo data.
      _enterPreview();
    }
  }

  /// No motion sensor (web/desktop): show believable demo data so the whole
  /// Walk screen reads correctly instead of sitting at zero.
  void _enterPreview() {
    _preview = true;
    _today = 7240;
    _status = StepsStatus.unavailable;
    notifyListeners();
  }

  void _onStep(int delta) {
    _today += delta;
    _preview = false;
    final todayKey = _key(DateTime.now());
    _storage.setStepsForDay(todayKey, _today);
    _maybeNotify(todayKey);
    _status = StepsStatus.ready;
    notifyListeners();
  }

  /// Fire a one-per-day celebration when the goal is reached, and a one-per-day
  /// nudge when halfway there.
  void _maybeNotify(String todayKey) {
    final g = goal;
    if (g <= 0 || _notifications == null || _preview) return;

    if (_today >= g && _storage.lastGoalDate != todayKey) {
      _storage.setLastGoalDate(todayKey);
      _notifications.goalReached(_today, g);
      _sound?.playComplete();
    } else if (_today >= g ~/ 2 &&
        _today < g &&
        _storage.lastHalfDate != todayKey) {
      _storage.setLastHalfDate(todayKey);
      _notifications.halfway(_today, g);
    }
  }

  /// Nudge listeners after the goal changes elsewhere (Settings).
  void refresh() => notifyListeners();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
