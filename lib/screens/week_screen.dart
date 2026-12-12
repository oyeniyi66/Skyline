import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/weather.dart';
import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/glass_panel.dart';
import '../widgets/gradient_background.dart';
import '../widgets/status_views.dart';
import '../widgets/temp_range_bar.dart';

class WeekScreen extends StatelessWidget {
  const WeekScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wx = context.watch<WeatherProvider>();

    Widget body;
    switch (wx.status) {
      case LoadStatus.idle:
      case LoadStatus.loading:
        body = const LoadingView();
        break;
      case LoadStatus.error:
        body = ErrorView(
          message: wx.error ?? 'Something went wrong.',
          offline: wx.isOffline,
          onRetry: wx.refresh,
        );
        break;
      case LoadStatus.ready:
        body = _WeekContent(days: wx.data!.days);
        break;
    }

    return GradientBackground(
      glow: AppAccents.week,
      child: RefreshIndicator(
        color: AppColors.violet,
        backgroundColor: AppColors.bg1,
        onRefresh: wx.refresh,
        child: body,
      ),
    );
  }
}

class _WeekContent extends StatelessWidget {
  const _WeekContent({required this.days});
  final List<DayPoint> days;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final weekMin = days.map((d) => d.tempMin).reduce(math.min);
    final weekMax = days.map((d) => d.tempMax).reduce(math.max);

    // Insights
    final warmest = days.reduce((a, b) => a.tempMax >= b.tempMax ? a : b);
    final wettest = days.reduce((a, b) => a.precipProb >= b.precipProb ? a : b);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSizes.pad, AppSizes.pad, AppSizes.pad, AppSizes.pad + 8),
      children: [
        Text('Next 7 days', style: AppText.label(28)),
        const SizedBox(height: 16),

        // Trend hero
        GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Temperature trend', style: AppText.small(12)),
              const SizedBox(height: 14),
              SizedBox(
                height: 92,
                child: _TrendChart(days: days),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _insight(Icons.local_fire_department_rounded, AppColors.solar,
                      'Warmest', '${_dayName(warmest, days)} ${settings.temp(warmest.tempMax)}'),
                  const SizedBox(width: 12),
                  _insight(Icons.umbrella_rounded, AppColors.azure,
                      'Wettest', '${_dayName(wettest, days)} ${wettest.precipProb}%'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.gap),

        // Day cards
        ...List.generate(days.length, (i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _DayCard(
              day: days[i],
              isToday: i == 0,
              weekMin: weekMin,
              weekMax: weekMax,
            ),
          );
        }),
      ],
    );
  }

  String _dayName(DayPoint d, List<DayPoint> days) =>
      days.indexOf(d) == 0 ? 'Today' : formatWeekday(d.date);

  Widget _insight(IconData icon, Color color, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppText.small(10)),
                  Text(value, style: AppText.label(13), overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Smooth sparkline of daily highs, with each day's point dotted and today
/// highlighted. Weekday labels sit beneath.
class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.days});
  final List<DayPoint> days;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: CustomPaint(
            size: Size.infinite,
            painter: _TrendPainter(days),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(days.length, (i) {
            return Expanded(
              child: Text(
                i == 0 ? 'Now' : formatWeekday(days[i].date).substring(0, 1),
                textAlign: TextAlign.center,
                style: AppText.small(11).copyWith(
                  color: i == 0 ? AppColors.violet : AppColors.textMuted,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.days);
  final List<DayPoint> days;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final highs = days.map((d) => d.tempMax).toList();
    final minV = highs.reduce(math.min);
    final maxV = highs.reduce(math.max);
    final span = (maxV - minV).abs() < 1 ? 1.0 : (maxV - minV);

    final n = days.length;
    final dx = size.width / (n - 1);
    final points = <Offset>[];
    for (var i = 0; i < n; i++) {
      final t = (highs[i] - minV) / span; // 0 bottom .. 1 top
      final y = size.height - 6 - t * (size.height - 12);
      points.add(Offset(i * dx, y));
    }

    // Area fill under the line.
    final area = Path()..moveTo(points.first.dx, size.height);
    for (final p in points) {
      area.lineTo(p.dx, p.dy);
    }
    area.lineTo(points.last.dx, size.height);
    area.close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.violet.withValues(alpha: 0.35),
            AppColors.violet.withValues(alpha: 0.0),
          ],
        ).createShader(Offset.zero & size),
    );

    // The line.
    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final cur = points[i];
      final midX = (prev.dx + cur.dx) / 2;
      line.cubicTo(midX, prev.dy, midX, cur.dy, cur.dx, cur.dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..color = AppColors.violet,
    );

    // Dots.
    for (var i = 0; i < points.length; i++) {
      final isToday = i == 0;
      canvas.drawCircle(points[i], isToday ? 5 : 3,
          Paint()..color = isToday ? AppColors.solar : AppColors.violet);
      if (isToday) {
        canvas.drawCircle(points[i], 9,
            Paint()..color = AppColors.solar.withValues(alpha: 0.25));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) => old.days != days;
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.isToday,
    required this.weekMin,
    required this.weekMax,
  });

  final DayPoint day;
  final bool isToday;
  final double weekMin;
  final double weekMax;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isToday ? AppColors.violet.withValues(alpha: 0.12) : AppColors.glassFill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isToday ? AppColors.violet.withValues(alpha: 0.5) : AppColors.glassBorder,
        ),
      ),
      child: Row(
        children: [
          // Day name
          SizedBox(
            width: 52,
            child: Text(isToday ? 'Today' : formatWeekday(day.date),
                style: AppText.label(15)),
          ),
          // Condition icon
          Icon(day.condition.dayIcon, size: 24, color: day.condition.color),
          const SizedBox(width: 10),
          // Rain chance
          SizedBox(
            width: 46,
            child: Row(
              children: [
                const Icon(Icons.water_drop, size: 11, color: AppColors.azure),
                const SizedBox(width: 2),
                Text('${day.precipProb}%', style: AppText.small(11)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // Low
          SizedBox(
            width: 32,
            child: Text(settings.temp(day.tempMin),
                style: AppText.body(14), textAlign: TextAlign.right),
          ),
          const SizedBox(width: 8),
          // Range bar
          Expanded(
            child: TempRangeBar(
              low: day.tempMin,
              high: day.tempMax,
              weekMin: weekMin,
              weekMax: weekMax,
            ),
          ),
          const SizedBox(width: 8),
          // High
          SizedBox(
            width: 36,
            child: Text(settings.temp(day.tempMax),
                style: AppText.label(15), textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}
