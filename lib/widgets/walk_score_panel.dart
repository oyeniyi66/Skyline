import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/walkability.dart';
import 'glass_panel.dart';

/// Shows the Walkability score as a coloured badge + label + a short line.
/// Skyline's signature "is it good to walk?" glance.
class WalkScorePanel extends StatelessWidget {
  const WalkScorePanel({
    super.key,
    required this.walkability,
    required this.subtitle,
  });

  final Walkability walkability;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = walkability.color;
    return GlassPanel(
      child: Row(
        children: [
          // Score badge with a progress ring feel.
          Container(
            width: 62,
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [c.withValues(alpha: 0.30), c.withValues(alpha: 0.05)],
              ),
              border: Border.all(color: c, width: 2),
            ),
            child: Text('${walkability.score}', style: AppText.label(22, color: c)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Walkability', style: AppText.small(12)),
                const SizedBox(height: 2),
                Text('${walkability.score}/100 · ${walkability.label}',
                    style: AppText.label(18, color: c)),
                const SizedBox(height: 4),
                Text(subtitle, style: AppText.body(13), maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
