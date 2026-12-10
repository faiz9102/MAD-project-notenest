import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class NumlLogo extends StatelessWidget {
  const NumlLogo({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'National University of Modern Languages',
    image: true,
    child: Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.94),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.secondaryAccent.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ClipOval(
        child: Image.asset(
          'assets/images/numl_logo.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Center(
            child: Text(
              'NUML',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.primaryAccent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
