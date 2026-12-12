import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'glass_panel.dart';

/// A small glass tile: an accent bar, a big value and a quiet label.
/// Used for the quick stats on Now, Walk and Air & UV.
class QuickTile extends StatelessWidget {
  const QuickTile({
    super.key,
    required this.value,
    required this.label,
    this.accent = AppColors.tealLight,
  });

  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 22,
            height: 3,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.label(20),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.small(11),
          ),
        ],
      ),
    );
  }
}
