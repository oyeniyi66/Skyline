import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Fills the screen with the shared base gradient and paints a soft "aurora"
/// glow in the screen's accent colour at the top, so each screen feels
/// distinct while the app stays one cohesive system.
class GradientBackground extends StatelessWidget {
  const GradientBackground({
    super.key,
    required this.child,
    this.gradient = kBaseGradient,
    this.glow,
  });

  final Widget child;
  final Gradient gradient;
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    final accent = glow ?? AppColors.solar;
    return Stack(
      children: [
        // Base canvas
        Positioned.fill(
          child: DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
        ),
        // Aurora glow, top-left
        Positioned(
          top: -140,
          left: -80,
          child: _Glow(color: accent, size: 360, opacity: 0.22),
        ),
        // Secondary softer glow, top-right
        Positioned(
          top: -60,
          right: -120,
          child: _Glow(color: accent, size: 300, opacity: 0.12),
        ),
        SafeArea(child: child),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size, required this.opacity});
  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}
