import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import 'backdrop_image.dart';

/// Always-dark hero container with local backdrop image + gradient overlay,
/// identical in both Light and Dark themes.
class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.child,
    this.assetPath = 'assets/images/hero_bg.jpg',
    this.height,
    this.kenBurns = false,
    this.scrimOpacity = 0.42,
    this.overlay = AppColors.heroOverlay,
    this.imageAlignment = Alignment.center,
    this.padding,
  });

  final Widget child;
  final String assetPath;
  final double? height;
  final bool kenBurns;
  final double scrimOpacity;
  final Gradient overlay;
  final Alignment imageAlignment;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Padding(
            padding:
                padding ??
                const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xs,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
            child: child,
          ),
        ),
      ),
    );

    final hero = AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BackdropImage(
        assetPath: assetPath,
        kenBurns: kenBurns,
        scrimOpacity: scrimOpacity,
        overlay: overlay,
        imageAlignment: imageAlignment,
        child: content,
      ),
    );

    if (height != null) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: double.infinity,
          minHeight: height!,
        ),
        child: hero,
      );
    }
    return SizedBox(width: double.infinity, child: hero);
  }
}
