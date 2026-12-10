import 'package:flutter/material.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import 'card_backdrop_graphic.dart';
import 'glass_card.dart';

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.compact = false,
    this.graphic,
    this.accentColor,
  });

  final int value;
  final String label;
  final IconData? icon;
  final bool compact;
  final CardGraphicType? graphic;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? Theme.of(context).colorScheme.secondary;
    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: accent),
            const SizedBox(height: AppSpacing.xxs),
          ],
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: value),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.slow,
            curve: AppMotion.easeOutCubic,
            builder: (context, count, _) => Text(
              '$count',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: accent, fontWeight: FontWeight.w800),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              letterSpacing: 0.6,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );

    if (graphic == null) {
      return GlassCard(padding: EdgeInsets.zero, child: content);
    }

    return GlassCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Stack(
          children: [
            Positioned.fill(
              child: CardBackdropGraphic(
                type: graphic!,
                accentColor: accent,
                compact: true,
              ),
            ),
            content,
          ],
        ),
      ),
    );
  }
}
