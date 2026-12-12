import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';

/// The "Sun" panel: a semicircular arc with the sun marker placed by how far
/// through the day we are, plus sunrise and sunset times beneath.
class SunArc extends StatelessWidget {
  const SunArc({
    super.key,
    required this.sunrise,
    required this.sunset,
    required this.now,
  });

  final DateTime sunrise;
  final DateTime sunset;
  final DateTime now;

  /// 0 at sunrise, 1 at sunset, clamped.
  double get _fraction {
    final total = sunset.difference(sunrise).inSeconds;
    if (total <= 0) return 0;
    final elapsed = now.difference(sunrise).inSeconds;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sun', style: AppText.label(16)),
        const SizedBox(height: 10),
        SizedBox(
          height: 96,
          width: double.infinity,
          child: CustomPaint(painter: _SunArcPainter(_fraction)),
        ),
        const SizedBox(height: 8),
        Builder(builder: (context) {
          final clock24h = context.watch<SettingsProvider>().clock24h;
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sunrise ${formatTime(sunrise, clock24h: clock24h)}',
                  style: AppText.small(12)),
              Text('Sunset ${formatTime(sunset, clock24h: clock24h)}',
                  style: AppText.small(12)),
            ],
          );
        }),
      ],
    );
  }
}

class _SunArcPainter extends CustomPainter {
  _SunArcPainter(this.fraction);
  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const pad = 14.0;

    // Half-ellipse from left baseline to right baseline, peaking at top.
    Offset pointAt(double t) {
      final angle = math.pi * (1 - t); // pi -> 0 across the arc
      final cx = w / 2;
      final rx = (w - pad * 2) / 2;
      final ry = h - pad;
      return Offset(cx + rx * math.cos(angle), h - ry * math.sin(angle));
    }

    // Build the arc path.
    final path = Path()..moveTo(pad, h);
    for (double t = 0; t <= 1.0; t += 0.02) {
      final p = pointAt(t);
      path.lineTo(p.dx, p.dy);
    }

    // Dim full arc.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.white.withValues(alpha: 0.18),
    );

    // Amber travelled portion.
    final travelled = Path()..moveTo(pad, h);
    for (double t = 0; t <= fraction; t += 0.02) {
      final p = pointAt(t);
      travelled.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      travelled,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..color = AppColors.sunAmber.withValues(alpha: 0.85),
    );

    // Sun marker with glow.
    final sun = pointAt(fraction);
    canvas.drawCircle(sun, 14, Paint()..color = AppColors.sunAmber.withValues(alpha: 0.25));
    canvas.drawCircle(sun, 7, Paint()..color = AppColors.sunAmber);
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter old) => old.fraction != fraction;
}
