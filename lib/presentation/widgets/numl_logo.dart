import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class NumlLogo extends StatelessWidget {
  const NumlLogo({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'National University of Modern Languages',
    image: true,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
      child: Image.asset(
        'assets/images/numl_logo.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.secondaryAccent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
            border: Border.all(
              color: AppColors.secondaryAccent.withValues(alpha: 0.46),
            ),
          ),
          child: Text(
            'NUML',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.secondaryAccent,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    ),
  );
}
