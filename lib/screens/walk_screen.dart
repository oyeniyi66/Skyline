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
import '../widgets/painters/steps_ring.dart';
import '../widgets/quick_tile.dart';
import '../widgets/walk_score_panel.dart';
import '../widgets/walk_timeline.dart';
import '../widgets/weekly_bars.dart';
import 'settings_screen.dart';

class WalkScreen extends StatefulWidget {
  const WalkScreen({super.key});

  @override
  State<WalkScreen> createState() => _WalkScreenState();
}

class _WalkScreenState extends State<WalkScreen> {
  @override
  void initState() {
    super.initState();
    // Ask for the activity-recognition permission and start counting.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StepsProvider>().start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final steps = context.watch<StepsProvider>();
    final settings = context.watch<SettingsProvider>();
    final wx = context.watch<WeatherProvider>();

    return GradientBackground(
      gradient: AppGradients.walk,
      glow: AppAccents.walk,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
            AppSizes.pad, AppSizes.pad, AppSizes.pad, AppSizes.pad + 8),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Today's walk", style: AppText.label(28)),
              if (steps.streak > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.sunAmber.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('🔥 ${steps.streak}-day streak',
                      style: AppText.small(12).copyWith(color: AppColors.sunAmber)),
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Tap the ring to edit your goal / body stats.
          Center(
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
              child: StepsRing(steps: steps.today, goal: steps.goal),
            ),
          ),
          const SizedBox(height: 10),

          if (steps.status == StepsStatus.denied) _permissionBanner(context),
          if (steps.status == StepsStatus.unavailable) _unavailableBanner(),

          const SizedBox(height: 10),

          // Walkability — is it a good time to be out?
          if (wx.data != null) ...[
            WalkScorePanel(
              walkability:
                  Walkability.now(wx.data!.current, aqi: wx.airQuality?.usAqi),
              subtitle: rainOutlook(wx.data!.hours, wx.data!.current.time,
                  clock24h: settings.clock24h),
            ),
            const SizedBox(height: AppSizes.gap),
          ],

          // Distance / calories / active minutes
          Row(
            children: [
              Expanded(
                child: QuickTile(
                  accent: AppColors.teal,
                  value: settings.distance(steps.distanceKm),
                  label: 'Distance',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: QuickTile(
                  accent: AppColors.coral,
                  value: '${steps.calories}',
                  label: 'Calories',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: QuickTile(
                  accent: AppColors.sunAmber,
                  value: '${steps.activeMinutes} min',
                  label: 'Active',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.gap),

          _BestTimeCard(
            data: wx.data,
            stepsToGo: steps.stepsToGo,
            settings: settings,
          ),
          const SizedBox(height: AppSizes.gap),

          // Weather-adaptive goal suggestion on great days.
          Builder(builder: (context) {
            if (wx.data == null) return const SizedBox.shrink();
            final score =
                Walkability.now(wx.data!.current, aqi: wx.airQuality?.usAqi).score;
            if (score < 70 || steps.goal >= 12000) {
              return const SizedBox.shrink();
            }
            final suggested = steps.goal + 2000;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.gap),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  settings.setStepGoal(suggested);
                  context.read<StepsProvider>().refresh();
                },
                child: GlassPanel(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Text('☀️', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Lovely out there. Aim for ${formatThousands(suggested)} today?',
                          style: AppText.body(14),
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.sunAmber),
                    ],
                  ),
                ),
              ),
            );
          }),

          // Weekly chart
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('This week', style: AppText.label(16)),
                const SizedBox(height: 16),
                WeeklyBars(
                  values: steps.weeklySteps,
                  todayIndex: steps.todayWeekdayIndex,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _permissionBanner(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: GlassPanel(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.directions_walk, color: AppColors.sunAmber),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Allow activity access to count your steps.',
                  style: AppText.body(14),
                ),
              ),
              TextButton(
                onPressed: () => context.read<StepsProvider>().start(),
                child: Text('Allow', style: AppText.small(13)),
              ),
            ],
          ),
        ),
      );

  Widget _unavailableBanner() => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: GlassPanel(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.mint, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Preview data. Live step counting starts on a real phone.',
                  style: AppText.small(12),
                ),
              ),
            ],
          ),
        ),
      );
}

class _BestTimeCard extends StatelessWidget {
  const _BestTimeCard({
    required this.data,
    required this.stepsToGo,
    required this.settings,
  });

  final WeatherData? data;
  final int stepsToGo;
  final SettingsProvider settings;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final window = data == null ? null : bestWalkWindow(data!.hours, now);

    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_walk_rounded, color: AppColors.tealLight, size: 18),
              const SizedBox(width: 6),
              Text('Best time to walk', style: AppText.label(15)),
            ],
          ),
          const SizedBox(height: 14),

          // Visual walkability-by-hour timeline for the rest of the day.
          if (data != null) ...[
            WalkTimeline(
              hours: data!.hours,
              now: now,
              bestHour: window?.start,
              clock24h: settings.clock24h,
            ),
            const SizedBox(height: 14),
          ],

          if (window == null)
            Text(
              'No clear window left today, so any time works. '
              'About ${formatThousands(stepsToGo)} steps to go.',
              style: AppText.body(14),
            )
          else ...[
            Text(
              formatWindow(window.start, window.end, clock24h: settings.clock24h),
              style: AppText.label(18, color: AppColors.sunAmber),
            ),
            const SizedBox(height: 4),
            Text(
              '${settings.temp(window.temp)}, UV ${window.uv.round()}, '
              '${window.noRain ? 'no rain' : '${window.rain}% rain'}. '
              'About ${formatThousands(stepsToGo)} steps to go.',
              style: AppText.body(14),
            ),
          ],
        ],
      ),
    );
  }
}
