import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';

/// Compact department filter dropdown designed to sit beside a search bar
/// (occupying less than half the screen width).
class DepartmentFilterDropdown extends StatelessWidget {
  const DepartmentFilterDropdown({
    super.key,
    required this.selectedDepartment,
    required this.onChanged,
  });

  final String? selectedDepartment;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasSelection =
        selectedDepartment != null && selectedDepartment!.isNotEmpty;

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: hasSelection
            ? colors.primaryContainer.withValues(alpha: 0.55)
            : colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(
          color: hasSelection ? colors.primary : colors.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: selectedDepartment,
          isExpanded: true,
          isDense: true,
          borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: hasSelection ? colors.primary : colors.onSurfaceVariant,
          ),
          style: theme.textTheme.labelMedium?.copyWith(
            color: hasSelection ? colors.primary : colors.onSurface,
            fontWeight: FontWeight.w600,
          ),
          selectedItemBuilder: (context) => [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Department',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final dept in AppConstants.departments)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  dept,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('All Departments'),
            ),
            for (final dept in AppConstants.departments)
              DropdownMenuItem<String?>(
                value: dept,
                child: Text(dept, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
