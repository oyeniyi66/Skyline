import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../theme/app_theme.dart';

/// Skyline's signature number: how good is it to walk right now (0–100)?
/// Blends temperature comfort, rain chance, UV, wind and air quality.
class Walkability {
  const Walkability(this.score);
  final int score; // 0–100

  String get label {
    if (score >= 80) return 'Great';
    if (score >= 60) return 'Good';
    if (score >= 40) return 'Fair';
    if (score >= 20) return 'Poor';
    return 'Avoid';
  }

  Color get color {
    if (score >= 80) return const Color(0xFF4CAF50);
    if (score >= 60) return AppColors.teal;
    if (score >= 40) return AppColors.sunAmber;
    if (score >= 20) return const Color(0xFFFF9800);
    return AppColors.coral;
  }

  /// Full score from current conditions (+ optional AQI).
  factory Walkability.now(CurrentWeather c, {int? aqi}) {
    final t = _tempScore(c.temp);
    // Current has no precip probability, so infer dryness from the code.
    final rain = _rainScoreFromCode(c.code);
    final uv = _uvScore(c.uv);
    final wind = _windScore(c.windSpeed);

    // Weights: temp .30, rain .28, uv .15, wind .12, aqi .15 (renormalized).
    var weighted = t * 0.30 + rain * 0.28 + uv * 0.15 + wind * 0.12;
    var weightSum = 0.30 + 0.28 + 0.15 + 0.12;
    if (aqi != null) {
      weighted += _aqiScore(aqi) * 0.15;
      weightSum += 0.15;
    }
    return Walkability((weighted / weightSum).round().clamp(0, 100));
  }

  /// Lighter per-hour score for the hourly heat strip (temp + rain + uv).
  static int hourScore(HourPoint h) {
    final t = _tempScore(h.temp);
    final rain = (100 - h.precipProb).toDouble();
    final uv = _uvScore(h.uv);
    final s = (t * 0.45 + rain * 0.35 + uv * 0.20);
    return s.round().clamp(0, 100);
  }

  static Color hourColor(int score) {
    if (score >= 75) return const Color(0xFF4CAF50);
    if (score >= 55) return AppColors.teal;
    if (score >= 35) return AppColors.sunAmber;
    return AppColors.coral;
  }

  // --- Sub-scores (all 0–100, higher = better) ---
  static double _tempScore(double c) =>
      (100 - (c - 20).abs() * 4).clamp(0, 100).toDouble();

  static double _uvScore(double uv) =>
      (100 - uv.clamp(0, 12) * 9).clamp(0, 100).toDouble();

  static double _windScore(double kmh) =>
      (100 - (kmh - 10).clamp(0, 100) * 4).clamp(0, 100).toDouble();

  static double _aqiScore(int aqi) =>
      (100 - aqi.clamp(0, 300) * 0.5).clamp(0, 100).toDouble();

  // Rough "is it raining" from the WMO code when no precip probability exists.
  static double _rainScoreFromCode(int code) {
    if (code >= 95) return 5; // thunderstorm
    if (code >= 80) return 25; // showers
    if (code >= 61) return 30; // rain
    if (code >= 51) return 55; // drizzle
    if (code >= 45) return 75; // fog
    if (code >= 1) return 95; // clouds-ish
    return 100; // clear
  }
}
