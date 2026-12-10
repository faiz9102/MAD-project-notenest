import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Reusable translucent circular back button that stays legible over dark hero
/// imagery as well as light/dark surfaces. 48x48 touch target, tooltip "Back".
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed, this.onDarkHero = true});

  final VoidCallback? onPressed;
  final bool onDarkHero;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bgColor = onDarkHero
        ? AppColors.backButtonBg
        : colors.surfaceContainerHighest.withValues(alpha: 0.9);
    final borderColor = onDarkHero
        ? AppColors.backButtonBorder
        : colors.outlineVariant;
    final iconColor = onDarkHero ? AppColors.white : colors.onSurface;

    return Tooltip(
      message: 'Back',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed ?? () => Navigator.of(context).maybePop(),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor),
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: iconColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
