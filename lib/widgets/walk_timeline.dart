import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../theme/app_theme.dart';
import '../utils/walkability.dart';

/// A compact bar-per-hour view of how good each upcoming daytime hour is for
/// walking. Each bar's height and colour come from that hour's walkability
/// score (green = great, amber = fair, red = avoid). The single best hour is
/// highlighted with a glow and its time, so "when should I walk?" is answered
/// at a glance.
class WalkTimeline extends StatelessWidget {
  const WalkTimeline({
    super.key,
    required this.hours,
    required this.now,
    this.bestHour,
    this.clock24h = false,
  });

  final List<HourPoint> hours;
  final DateTime now;
  final DateTime? bestHour; // the hour to spotlight, if any
  final bool clock24h;

  @override
  Widget build(BuildContext context) {
    final upcoming = hours.where((h) {
      final sameDay = h.time.year == now.year &&
          h.time.month == now.month &&
          h.time.day == now.day;
      return sameDay &&
          h.time.hour >= now.hour &&
          h.time.hour >= 6 &&
          h.time.hour <= 20;
    }).take(14).toList();

    if (upcoming.length < 2) return const SizedBox.shrink();

    final labelStep = upcoming.length > 8 ? 3 : 2;

    return SizedBox(
      height: 92,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < upcoming.length; i++)
            Expanded(
              child: _Bar(
                hour: upcoming[i],
                isBest: bestHour != null &&
                    upcoming[i].time.hour == bestHour!.hour,
                showLabel: i % labelStep == 0 ||
                    (bestHour != null && upcoming[i].time.hour == bestHour!.hour),
                clock24h: clock24h,
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.hour,
    required this.isBest,
    required this.showLabel,
    required this.clock24h,
  });

  final HourPoint hour;
  final bool isBest;
  final bool showLabel;
  final bool clock24h;

  @override
  Widget build(BuildContext context) {
    final score = Walkability.hourScore(hour);
    final color = Walkability.hourColor(score);
    final barHeight = 8.0 + (score / 100) * 54.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (isBest)
            Icon(Icons.star_rounded, size: 12, color: color)
          else
            const SizedBox(height: 12),
          const SizedBox(height: 2),
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            height: barHeight,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isBest ? 1.0 : 0.55),
              borderRadius: BorderRadius.circular(6),
              boxShadow: isBest
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.6),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 14,
            child: showLabel
                ? Text(
                    _shortHour(hour.time, clock24h),
                    style: AppText.small(10).copyWith(
                      color: isBest
                          ? AppColors.white
                          : AppColors.white.withValues(alpha: 0.5),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  String _shortHour(DateTime t, bool clock24h) {
    if (clock24h) return '${t.hour}';
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h${t.hour < 12 ? 'a' : 'p'}';
  }
}
