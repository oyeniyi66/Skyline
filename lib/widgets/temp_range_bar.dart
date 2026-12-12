import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A low-to-high temperature range bar, positioned within the week's overall
/// min/max so the 7-day rows line up visually (like the mockup).
class TempRangeBar extends StatelessWidget {
  const TempRangeBar({
    super.key,
    required this.low,
    required this.high,
    required this.weekMin,
    required this.weekMax,
  });

  final double low;
  final double high;
  final double weekMin;
  final double weekMax;

  @override
  Widget build(BuildContext context) {
    final span = (weekMax - weekMin).abs() < 0.5 ? 1.0 : (weekMax - weekMin);
    final startFrac = ((low - weekMin) / span).clamp(0.0, 1.0);
    final endFrac = ((high - weekMin) / span).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final left = w * startFrac;
        final width = (w * (endFrac - startFrac)).clamp(10.0, w);
        return SizedBox(
          height: 6,
          child: Stack(
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Positioned(
                left: left,
                child: Container(
                  height: 6,
                  width: width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: const LinearGradient(
                      colors: [AppColors.teal, AppColors.sunAmber],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
