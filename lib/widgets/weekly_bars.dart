import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Weekly step bar chart (Mon..Sun). Today's bar is highlighted teal; the
/// rest are quiet white. Bars animate up on first build.
class WeeklyBars extends StatelessWidget {
  const WeeklyBars({
    super.key,
    required this.values,
    required this.todayIndex,
    this.height = 120,
  });

  final List<int> values; // length 7, Mon..Sun
  final int todayIndex; // 0 = Mon
  final double height;

  static const _labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final maxVal = (values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b));
    final safeMax = maxVal <= 0 ? 1 : maxVal;

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (i) {
          final isToday = i == todayIndex;
          final frac = (values[i] / safeMax).clamp(0.0, 1.0);
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: frac),
                      duration: Duration(milliseconds: 500 + i * 60),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return Container(
                          width: 14,
                          height: (height - 26) * value,
                          decoration: BoxDecoration(
                            color: isToday
                                ? AppColors.teal
                                : AppColors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(7),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _labels[i],
                  style: AppText.small(11).copyWith(
                    color: isToday ? AppColors.tealLight : null,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
