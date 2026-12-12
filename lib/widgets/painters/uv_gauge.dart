import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// A horizontal UV gradient bar (green -> red) with a white marker at the
/// current UV index (0–11+).
class UvGauge extends StatelessWidget {
  const UvGauge({super.key, required this.uv});
  final double uv;

  @override
  Widget build(BuildContext context) {
    final t = (uv / 11).clamp(0.0, 1.0);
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
                      Color(0xFF4CAF50), // low
                      Color(0xFFFFEB3B), // moderate
                      Color(0xFFFF9800), // high
                      Color(0xFFFF5252), // very high
                      Color(0xFFAB47BC), // extreme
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
