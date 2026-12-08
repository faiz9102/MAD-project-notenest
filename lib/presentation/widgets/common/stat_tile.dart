import 'package:flutter/material.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import 'glass_card.dart';

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.compact = false,
  });

  final int value;
  final String label;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: EdgeInsets.symmetric(
      horizontal: compact ? AppSpacing.sm : AppSpacing.md,
      vertical: AppSpacing.md,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(height: AppSpacing.xs),
        ],
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: value),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.slow,
          curve: AppMotion.easeOutCubic,
          builder: (context, count, _) => Text(
            '$count',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: Theme.of(context).colorScheme.secondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            letterSpacing: 0.8,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}
