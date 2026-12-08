import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import 'accent_text.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.accentWord,
    this.onViewAll,
    this.viewAllLabel = 'View all',
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final String? accentWord;
  final VoidCallback? onViewAll;
  final String viewAllLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = accentWord;
    final titleWidget = accent != null && title.contains(accent)
        ? _HighlightedTitle(title: title, accent: accent)
        : Text(title, style: theme.textTheme.headlineSmall);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              titleWidget,
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (onViewAll != null)
          TextButton(onPressed: onViewAll, child: Text(viewAllLabel)),
      ],
    );
  }
}

class _HighlightedTitle extends StatelessWidget {
  const _HighlightedTitle({required this.title, required this.accent});

  final String title;
  final String accent;

  @override
  Widget build(BuildContext context) {
    final index = title.indexOf(accent);
    return AccentText(
      before: title.substring(0, index),
      accent: accent,
      after: title.substring(index + accent.length),
      style: Theme.of(context).textTheme.headlineSmall,
    );
  }
}
