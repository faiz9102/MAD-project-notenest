import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/semester_model.dart';
import 'common/animated_pressable.dart';
import 'common/backdrop_image.dart';

class SemesterCard extends StatelessWidget {
  const SemesterCard({super.key, required this.semester, required this.onTap});

  final SemesterModel semester;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedPressable(
    semanticLabel: 'Open ${semester.displayLabel}',
    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: BackdropImage(
        assetPath: 'assets/images/semester_${semester.number}.jpg',
        overlay: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x3310151B), Color(0x8010151B), Color(0xF20B0F14)],
          stops: [0, 0.5, 1],
        ),
        scrimOpacity: 0.42,
        child: _SemesterCardContent(semester: semester),
      ),
    ),
  );
}

class _SemesterCardContent extends StatelessWidget {
  const _SemesterCardContent({required this.semester});

  final SemesterModel semester;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryAccent.withValues(alpha: 0.86),
                borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
              ),
              child: Text(
                'SEM ${semester.number}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_outward_rounded,
              color: AppColors.white,
              size: 16,
            ),
          ],
        ),
        const Spacer(),
        Text(
          semester.displayLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: AppColors.white, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          '${semester.courseCount} ${semester.courseCount == 1 ? 'course' : 'courses'}',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Row(
          children: [
            Expanded(
              child: Text(
                'Browse',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.secondaryAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.secondaryAccent,
              size: 14,
            ),
          ],
        ),
      ],
    ),
  );
}
