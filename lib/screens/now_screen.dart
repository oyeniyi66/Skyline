import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/weather.dart';
import '../providers/settings_provider.dart';
import '../providers/steps_provider.dart';
import '../providers/weather_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/walk_advice.dart';
import '../utils/walkability.dart';
import '../widgets/glass_panel.dart';
import '../widgets/gradient_background.dart';
import '../widgets/painters/sun_arc.dart';
import '../widgets/quick_tile.dart';
import '../widgets/status_views.dart';
import '../widgets/walk_score_panel.dart';
import 'settings_screen.dart';

class NowScreen extends StatelessWidget {
  const NowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wx = context.watch<WeatherProvider>();

    Widget body;
    switch (wx.status) {
      case LoadStatus.idle:
      case LoadStatus.loading:
        body = const LoadingView(message: 'Reading the sky…');
        break;
      case LoadStatus.error:
        body = ErrorView(
          message: wx.error ?? 'Something went wrong.',
          offline: wx.isOffline,
          onRetry: wx.refresh,
        );
        break;
      case LoadStatus.ready:
        body = _NowContent(data: wx.data!);
        break;
    }

    return GradientBackground(
      gradient: AppGradients.now,
      glow: AppAccents.now,
      child: RefreshIndicator(
        color: AppColors.sunAmber,
        backgroundColor: AppColors.ink,
        onRefresh: wx.refresh,
        child: body,
      ),
    );
  }
}

class _NowContent extends StatelessWidget {
  const _NowContent({required this.data});
  final WeatherData data;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final steps = context.watch<StepsProvider>();
    final wx = context.watch<WeatherProvider>();
    final cur = data.current;
    final today = data.today;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
          AppSizes.pad, AppSizes.pad, AppSizes.pad, AppSizes.pad + 8),
      children: [
        // Location + unit toggle
        Row(
          children: [
            const Icon(Icons.location_on, size: 18, color: AppColors.white),
            const SizedBox(width: 6),
            Expanded(
              child: Text(wx.place?.label ?? '—',
                  style: AppText.label(16), overflow: TextOverflow.ellipsis),
            ),
            const _UnitToggle(),
            IconButton(
              padding: const EdgeInsets.only(left: 8),
              constraints: const BoxConstraints(),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
              icon: Icon(Icons.settings_rounded,
                  color: AppColors.white.withValues(alpha: 0.85)),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Hero: huge temp + glowing sun
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(settings.temp(cur.temp), style: AppText.temp(104)),
            const Spacer(),
            _GlowingCondition(isDay: cur.isDay, icon: cur.condition.icon(cur.isDay), color: cur.condition.color),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${cur.condition.label}, feels like ${settings.temp(cur.feelsLike)}',
          style: AppText.body(16),
        ),
        const SizedBox(height: 4),
        Text(
          'H ${settings.temp(today.tempMax)}   L ${settings.temp(today.tempMin)}',
          style: AppText.small(14),
        ),
        const SizedBox(height: AppSizes.gap),

        // Walkability — Skyline's signature score
        WalkScorePanel(
          walkability: Walkability.now(cur, aqi: wx.airQuality?.usAqi),
          subtitle: rainOutlook(data.hours, cur.time, clock24h: settings.clock24h),
        ),
        const SizedBox(height: AppSizes.gap),

        // Hourly strip
        _HourlyStrip(data: data),
        const SizedBox(height: AppSizes.gap),

        // Quick tiles
        Row(
          children: [
            Expanded(
              child: QuickTile(
                accent: AppColors.sunAmber,
                value: '${cur.uvIndex}',
                label: 'UV · ${cur.uvLevel}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickTile(
                accent: AppColors.teal,
                value: (steps.status == StepsStatus.ready || steps.isPreview)
                    ? formatThousands(steps.today)
                    : '—',
                label: 'Steps today',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickTile(
                accent: AppColors.tealLight,
                value: '${cur.windSpeed.round()}',
                label: 'Wind km/h',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.gap),

        // Sun panel
        if (today.sunrise != null && today.sunset != null)
          GlassPanel(
            child: SunArc(
              sunrise: today.sunrise!,
              sunset: today.sunset!,
              now: cur.time,
            ),
          ),
      ],
    );
  }
}

/// The one bold element on Now: a glowing sun (or moon at night).
class _GlowingCondition extends StatelessWidget {
  const _GlowingCondition({required this.isDay, required this.icon, required this.color});
  final bool isDay;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.55),
            color.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: Center(
        child: Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 28, spreadRadius: 4),
            ],
          ),
          child: Icon(icon, size: 36, color: AppColors.ink.withValues(alpha: 0.8)),
        ),
      ),
    );
  }
}

/// Small °C / °F pill. Taps flip the app-wide unit.
class _UnitToggle extends StatelessWidget {
  const _UnitToggle();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final useF = settings.useFahrenheit;

    Widget seg(String text, bool active) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: active ? AppColors.sunAmber : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            text,
            style: AppText.small(12).copyWith(
              color: active ? AppColors.ink : AppColors.white.withValues(alpha: 0.7),
            ),
          ),
        );

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        settings.toggleUnit();
      },
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: AppColors.glassFill,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [seg('°C', !useF), seg('°F', useF)],
        ),
      ),
    );
  }
}

class _HourlyStrip extends StatelessWidget {
  const _HourlyStrip({required this.data});
  final WeatherData data;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final hours = data.nextHours(24);
    final nowHour = DateTime(data.current.time.year, data.current.time.month,
        data.current.time.day, data.current.time.hour);

    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 10),
            child: Row(
              children: [
                Text('Next 24 hours', style: AppText.small(12)),
                const Spacer(),
                Icon(Icons.swipe, size: 14, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text('swipe', style: AppText.small(10)),
                const SizedBox(width: 12),
              ],
            ),
          ),
          SizedBox(
            height: 108,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: hours.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, i) {
                final h = hours[i];
                final isNow = h.time == nowHour;
                return Container(
                  width: 50,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isNow ? AppColors.solar.withValues(alpha: 0.12) : null,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isNow ? 'Now' : formatHour(h.time, clock24h: settings.clock24h),
                        style: AppText.small(11),
                      ),
                      const SizedBox(height: 8),
                      Icon(h.condition.icon(h.isDay), size: 19, color: h.condition.color),
                      const SizedBox(height: 8),
                      Text(settings.temp(h.temp), style: AppText.label(14)),
                      const SizedBox(height: 8),
                      Container(
                        width: 18,
                        height: 3,
                        decoration: BoxDecoration(
                          color: Walkability.hourColor(Walkability.hourScore(h)),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
