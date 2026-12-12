import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Broad condition groups we care about for icons and colours.
enum ConditionGroup { clear, partly, cloudy, fog, drizzle, rain, showers, snow, thunder }

/// A resolved weather condition: a label, a day and night icon, and an accent colour.
/// This is the ONE place Open-Meteo WMO weather codes are interpreted.
class WeatherCondition {
  const WeatherCondition({
    required this.group,
    required this.label,
    required this.dayIcon,
    required this.nightIcon,
    required this.color,
  });

  final ConditionGroup group;
  final String label;
  final IconData dayIcon;
  final IconData nightIcon;
  final Color color;

  IconData icon(bool isDay) => isDay ? dayIcon : nightIcon;

  /// Map a WMO weather code (0–99) to a [WeatherCondition].
  static WeatherCondition fromCode(int code) {
    switch (code) {
      case 0:
        return const WeatherCondition(
          group: ConditionGroup.clear,
          label: 'Sunny',
          dayIcon: Icons.wb_sunny_rounded,
          nightIcon: Icons.nightlight_round,
          color: AppColors.sunAmber,
        );
      case 1:
        return const WeatherCondition(
          group: ConditionGroup.clear,
          label: 'Mainly clear',
          dayIcon: Icons.wb_sunny_outlined,
          nightIcon: Icons.nightlight_outlined,
          color: AppColors.sunAmber,
        );
      case 2:
        return const WeatherCondition(
          group: ConditionGroup.partly,
          label: 'Partly cloudy',
          dayIcon: Icons.cloud_queue_rounded,
          nightIcon: Icons.cloud_queue_rounded,
          color: AppColors.tealLight,
        );
      case 3:
        return const WeatherCondition(
          group: ConditionGroup.cloudy,
          label: 'Cloudy',
          dayIcon: Icons.cloud_rounded,
          nightIcon: Icons.cloud_rounded,
          color: AppColors.tealLight,
        );
      case 45:
      case 48:
        return const WeatherCondition(
          group: ConditionGroup.fog,
          label: 'Fog',
          dayIcon: Icons.foggy,
          nightIcon: Icons.foggy,
          color: AppColors.tealLight,
        );
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return const WeatherCondition(
          group: ConditionGroup.drizzle,
          label: 'Drizzle',
          dayIcon: Icons.grain_rounded,
          nightIcon: Icons.grain_rounded,
          color: AppColors.teal,
        );
      case 61:
        return const WeatherCondition(
          group: ConditionGroup.rain,
          label: 'Light rain',
          dayIcon: Icons.water_drop_outlined,
          nightIcon: Icons.water_drop_outlined,
          color: AppColors.teal,
        );
      case 63:
        return const WeatherCondition(
          group: ConditionGroup.rain,
          label: 'Rain',
          dayIcon: Icons.water_drop_rounded,
          nightIcon: Icons.water_drop_rounded,
          color: AppColors.teal,
        );
      case 65:
      case 66:
      case 67:
        return const WeatherCondition(
          group: ConditionGroup.rain,
          label: 'Heavy rain',
          dayIcon: Icons.water_drop_rounded,
          nightIcon: Icons.water_drop_rounded,
          color: AppColors.teal,
        );
      case 71:
      case 73:
      case 75:
      case 77:
        return const WeatherCondition(
          group: ConditionGroup.snow,
          label: 'Snow',
          dayIcon: Icons.ac_unit_rounded,
          nightIcon: Icons.ac_unit_rounded,
          color: AppColors.white,
        );
      case 80:
      case 81:
      case 82:
        return const WeatherCondition(
          group: ConditionGroup.showers,
          label: 'Showers',
          dayIcon: Icons.grain_rounded,
          nightIcon: Icons.grain_rounded,
          color: AppColors.teal,
        );
      case 85:
      case 86:
        return const WeatherCondition(
          group: ConditionGroup.snow,
          label: 'Snow showers',
          dayIcon: Icons.ac_unit_rounded,
          nightIcon: Icons.ac_unit_rounded,
          color: AppColors.white,
        );
      case 95:
        return const WeatherCondition(
          group: ConditionGroup.thunder,
          label: 'Storms',
          dayIcon: Icons.thunderstorm_rounded,
          nightIcon: Icons.thunderstorm_rounded,
          color: AppColors.coral,
        );
      case 96:
      case 99:
        return const WeatherCondition(
          group: ConditionGroup.thunder,
          label: 'Thunderstorm',
          dayIcon: Icons.thunderstorm_rounded,
          nightIcon: Icons.thunderstorm_rounded,
          color: AppColors.coral,
        );
      default:
        return const WeatherCondition(
          group: ConditionGroup.cloudy,
          label: 'Unknown',
          dayIcon: Icons.cloud_outlined,
          nightIcon: Icons.cloud_outlined,
          color: AppColors.tealLight,
        );
    }
  }
}
