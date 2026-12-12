import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Horizontal US-AQI gradient bar (green → maroon) with a marker at the
/// current value (scale 0–300+).
class AqiGauge extends StatelessWidget {
  const AqiGauge({super.key, required this.aqi});
  final int aqi;

  @override
  Widget build(BuildContext context) {
    final t = (aqi / 300).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const markerSize = 18.0;
        final x = (width - markerSize) * t;
        return SizedBox(
          height: markerSize,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF4CAF50), // Good 0–50
                      Color(0xFFFFEB3B), // Moderate 51–100
                      Color(0xFFFF9800), // Sensitive 101–150
                      Color(0xFFFF5252), // Unhealthy 151–200
                      Color(0xFFAB47BC), // Very unhealthy 201–300
                      Color(0xFF7E1F2E), // Hazardous 300+
                    ],
                  ),
                ),
              ),
              Positioned(
                left: x,
                child: Container(
                  width: markerSize,
                  height: markerSize,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.ink, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.white.withValues(alpha: 0.4),
                        blurRadius: 8,
                      ),
                    ],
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
