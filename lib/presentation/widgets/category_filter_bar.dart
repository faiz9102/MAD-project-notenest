import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../data/models/note_model.dart';

/// Horizontal filter chips for All / Notes / Past Papers.
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xxs,
    ),
  });

  final NoteCategory? selectedCategory;
  final ValueChanged<NoteCategory?> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        children: [
          _CategoryChip(
            label: 'All',
            selected: selectedCategory == null,
            onSelected: () => onSelected(null),
          ),
          for (final category in NoteCategory.values)
            _CategoryChip(
              label: category.label,
              selected: selectedCategory == category,
              onSelected: () => onSelected(category),
            ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.xs),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
    ),
  );
}
