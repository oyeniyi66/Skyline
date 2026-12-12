import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/steps_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_panel.dart';
import '../widgets/gradient_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();

    return Scaffold(
      body: GradientBackground(
        gradient: AppGradients.now,
        glow: AppAccents.now,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSizes.pad, 8, AppSizes.pad, 32),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back, color: AppColors.white),
                ),
                const SizedBox(width: 4),
                Text('Settings', style: AppText.label(24)),
              ],
            ),
            const SizedBox(height: 12),

            _section('Units'),
            GlassPanel(
              child: Column(
                children: [
                  _SegmentRow(
                    label: 'Temperature',
                    options: const ['°C', '°F'],
                    selected: s.useFahrenheit ? 1 : 0,
                    onSelected: (i) => s.setUseFahrenheit(i == 1),
                  ),
                  const _Gap(),
                  _SegmentRow(
                    label: 'Distance',
                    options: const ['km', 'mi'],
                    selected: s.useMiles ? 1 : 0,
                    onSelected: (i) => s.setUseMiles(i == 1),
                  ),
                  const _Gap(),
                  _SegmentRow(
                    label: 'Clock',
                    options: const ['12h', '24h'],
                    selected: s.clock24h ? 1 : 0,
                    onSelected: (i) => s.setClock24h(i == 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.gap),

            _section('Walking'),
            GlassPanel(
              child: Column(
                children: [
                  _StepperRow(
                    label: 'Daily step goal',
                    value: '${s.stepGoal}',
                    onMinus: () {
                      s.setStepGoal(s.stepGoal - 500);
                      context.read<StepsProvider>().refresh();
                    },
                    onPlus: () {
                      s.setStepGoal(s.stepGoal + 500);
                      context.read<StepsProvider>().refresh();
                    },
                  ),
                  const _Gap(),
                  _SliderRow(
                    label: 'Height',
                    value: s.heightCm,
                    min: 120,
                    max: 220,
                    unit: 'cm',
                    onChanged: s.setHeightCm,
                  ),
                  const _Gap(),
                  _SliderRow(
                    label: 'Weight',
                    value: s.weightKg,
                    min: 30,
                    max: 200,
                    unit: 'kg',
                    onChanged: s.setWeightKg,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Center(child: Text('Skyline · weather & walking', style: AppText.small(12))),
          ],
        ),
      ),
    );
  }

  Widget _section(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(text, style: AppText.small(13)),
      );
}

class _Gap extends StatelessWidget {
  const _Gap();
  @override
  Widget build(BuildContext context) => const SizedBox(height: 18);
}

class _SegmentRow extends StatelessWidget {
  const _SegmentRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });
  final String label;
  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppText.label(15)),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: AppColors.glassFill,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(options.length, (i) {
              final active = i == selected;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(i);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: active ? AppColors.sunAmber : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    options[i],
                    style: AppText.small(13).copyWith(
                      color: active ? AppColors.ink : AppColors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });
  final String label;
  final String value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, VoidCallback onTap) => GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.glassFill,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Icon(icon, size: 18, color: AppColors.white),
          ),
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppText.label(15)),
        Row(
          children: [
            btn(Icons.remove, onMinus),
            SizedBox(
              width: 68,
              child: Text(value, textAlign: TextAlign.center, style: AppText.label(16)),
            ),
            btn(Icons.add, onPlus),
          ],
        ),
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.onChanged,
  });
  final String label;
  final double value;
  final double min;
  final double max;
  final String unit;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppText.label(15)),
            Text('${value.round()} $unit', style: AppText.small(13)),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: AppColors.sunAmber,
            inactiveTrackColor: AppColors.white.withValues(alpha: 0.15),
            thumbColor: AppColors.sunAmber,
            overlayColor: AppColors.sunAmber.withValues(alpha: 0.2),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
