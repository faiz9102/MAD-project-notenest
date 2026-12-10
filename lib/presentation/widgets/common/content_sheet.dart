import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';

/// Rounded-top 28px content sheet that overlaps a [HeroSection] by ~24px
/// and adapts its surface background to the active theme.
class ContentSheet extends StatelessWidget {
  const ContentSheet({
    super.key,
    required this.child,
    this.overlap = AppSpacing.heroOverlap,
    this.padding = EdgeInsets.zero,
    this.backgroundColor,
  });

  final Widget child;
  final double overlap;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;
    return Transform.translate(
      offset: Offset(0, -overlap),
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSpacing.largeRadius),
          ),
        ),
        child: child,
      ),
    );
  }
}
