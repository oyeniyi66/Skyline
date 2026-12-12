import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';

/// Animated progress ring of today's steps against the goal.
class StepsRing extends StatelessWidget {
  const StepsRing({
    super.key,
    required this.steps,
    required this.goal,
    this.size = 220,
  });

  final int steps;
  final int goal;
  final double size;

  @override
  Widget build(BuildContext context) {
    final target = goal == 0 ? 0.0 : (steps / goal).clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) {
          return CustomPaint(
            painter: _RingPainter(value),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(formatThousands(steps), style: AppText.temp(46)),
                  const SizedBox(height: 4),
                  Text('of ${formatThousands(goal)} steps',
                      style: AppText.small(13)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 8;
    const stroke = 14.0;
    const start = -math.pi / 2; // top

    // Track.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = AppColors.white.withValues(alpha: 0.10),
    );

    // Progress sweep with a teal -> amber gradient.
    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweep = 2 * math.pi * progress;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        colors: [AppColors.teal, AppColors.sunAmber, AppColors.sunAmber],
        transform: GradientRotation(-math.pi / 2),
      ).createShader(rect);

    canvas.drawArc(rect, start, sweep, false, paint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}
