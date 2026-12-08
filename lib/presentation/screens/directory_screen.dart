import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/course_model.dart';
import '../../data/models/note_model.dart';
import '../../data/models/semester_model.dart';
import '../../logic/directory/directory_bloc.dart';
import '../../logic/directory/directory_event.dart';
import '../../logic/directory/directory_state.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_event.dart';
import '../../logic/saved/saved_state.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/note_card.dart';
import '../widgets/semester_card.dart';
import '../widgets/common/backdrop_image.dart';
import 'note_detail_screen.dart';

/// Directory tab: 3-level drill-down (Semesters -> Courses -> Notes).
class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DirectoryBloc, DirectoryState>(
      builder: (context, state) {
        final canNavigateUp = state.selectedSemester != null;

        return PopScope(
          canPop: !canNavigateUp,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && canNavigateUp) {
              context.read<DirectoryBloc>().add(
                const NavigateBackInDirectory(),
              );
            }
          },
          child: Scaffold(
            appBar: AppBar(
              toolbarHeight: 116,
              leading: canNavigateUp
                  ? IconButton(
                      tooltip: 'Back',
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => context.read<DirectoryBloc>().add(
                        const NavigateBackInDirectory(),
                      ),
                    )
                  : null,
              foregroundColor: AppColors.textPrimary,
              title: Text(
                _appBarTitle(state),
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: AppColors.textPrimary),
              ),
              flexibleSpace: const BackdropImage(
                assetPath: 'assets/images/section_bg_2.jpg',
                overlay: AppColors.heroOverlay,
                scrimOpacity: 0.58,
              ),
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) =>
                        context.read<DirectoryBloc>().add(SearchNotes(value)),
                    decoration: InputDecoration(
                      hintText: 'Search notes, courses, authors...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                context.read<DirectoryBloc>().add(
                                  const SearchNotes(''),
                                );
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                ),
                if (canNavigateUp) _BreadcrumbBar(state: state),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: AppMotion.normal,
                    child: _buildLevelContent(context, state),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _appBarTitle(DirectoryState state) {
    if (state.selectedCourse != null) {
      return state.selectedCourse!.code;
    }
    if (state.selectedSemester != null) {
      return state.selectedSemester!.displayLabel;
    }
    return 'Academic Directory';
  }

  Widget _buildLevelContent(BuildContext context, DirectoryState state) {
    if (state.isLoading) {
      return const Center(
        key: ValueKey('loading'),
        child: CircularProgressIndicator(),
      );
    }

    if (state.errorMessage != null) {
      return EmptyStateWidget(
        key: const ValueKey('error'),
        icon: Icons.error_outline_rounded,
        title: 'Something went wrong',
        subtitle: state.errorMessage!,
        actionLabel: 'Reload',
        onAction: () =>
            context.read<DirectoryBloc>().add(const LoadDirectoryHome()),
      );
    }

    if (state.searchQuery.isNotEmpty) {
      return BlocBuilder<SavedBloc, SavedState>(
        builder: (context, savedState) {
          final savedIds = savedState is SavedLoaded
              ? savedState.savedIds
              : const <String>{};
          final notes = state.filteredSearchResults;
          if (notes.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.search_off_rounded,
              title: 'No matching resources',
              subtitle: 'Try a different title, course code, or author.',
            );
          }
          return ListView.separated(
            key: const ValueKey('search-results'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: notes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final note = notes[index];
              return NoteCard(
                note: note,
                isSaved: savedIds.contains(note.id),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NoteDetailScreen(note: note),
                  ),
                ),
                onToggleSave: () =>
                    context.read<SavedBloc>().add(ToggleSaveNote(note)),
              );
            },
          );
        },
      );
    }

    // Level 3: Notes for selected course
    if (state.selectedCourse != null) {
      return _CourseNotesLevel(
        key: ValueKey('notes_${state.selectedCourse!.id}'),
        state: state,
      );
    }

    // Level 2: Courses for selected semester
    if (state.selectedSemester != null) {
      return _CoursesLevel(
        key: ValueKey('courses_${state.selectedSemester!.id}'),
        semester: state.selectedSemester!,
        courses: state.courses,
      );
    }

    // Level 1: Semesters grid
    return _SemestersLevel(
      key: const ValueKey('semesters'),
      semesters: state.semesters,
    );
  }
}

class _BreadcrumbBar extends StatelessWidget {
  const _BreadcrumbBar({required this.state});

  final DirectoryState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semester = state.selectedSemester;
    final course = state.selectedCourse;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.tightRadius),
              onTap: () => context.read<DirectoryBloc>().add(
                const ResetDirectoryToRoot(),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.folder_outlined,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Semesters',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (semester != null) ...[
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
              InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.tightRadius),
                onTap: course != null
                    ? () => context.read<DirectoryBloc>().add(
                        const NavigateBackInDirectory(),
                      )
                    : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Text(
                    semester.displayLabel,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: course != null
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                      fontWeight: course != null
                          ? FontWeight.w600
                          : FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
            if (course != null) ...[
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  course.code,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SemestersLevel extends StatelessWidget {
  const _SemestersLevel({super.key, required this.semesters});

  final List<SemesterModel> semesters;

  @override
  Widget build(BuildContext context) {
    if (semesters.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.school_outlined,
        title: 'No semesters available',
        subtitle: 'Academic semesters will appear here once configured.',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.98,
      ),
      itemCount: semesters.length,
      itemBuilder: (context, index) {
        final semester = semesters[index];
        return SemesterCard(
          semester: semester,
          onTap: () =>
              context.read<DirectoryBloc>().add(SelectSemester(semester)),
        );
      },
    );
  }
}

class _CoursesLevel extends StatelessWidget {
  const _CoursesLevel({
    super.key,
    required this.semester,
    required this.courses,
  });

  final SemesterModel semester;
  final List<CourseModel> courses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (courses.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.menu_book_outlined,
        title: 'No courses in ${semester.displayLabel}',
        subtitle: 'Courses for this semester have not been added yet.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: courses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final course = courses[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () =>
                context.read<DirectoryBloc>().add(SelectCourse(course)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.chipRadius,
                      ),
                    ),
                    child: Text(
                      course.code,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${course.department} • ${course.noteCount} ${course.noteCount == 1 ? 'Note' : 'Notes'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CourseNotesLevel extends StatelessWidget {
  const _CourseNotesLevel({super.key, required this.state});

  final DirectoryState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final course = state.selectedCourse!;
    final filteredNotes = state.filteredNotes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                course.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                course.department,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        CategoryFilterBar(
          selectedCategory: state.activeCategoryFilter,
          onSelected: (category) =>
              context.read<DirectoryBloc>().add(FilterByCategory(category)),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('All'),
                  selected: state.activeFileTypeFilter == null,
                  onSelected: (_) => context.read<DirectoryBloc>().add(
                    const FilterByFileType(null),
                  ),
                ),
              ),
              for (final type in NoteFileType.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type.label),
                    selected: state.activeFileTypeFilter == type,
                    onSelected: (_) => context.read<DirectoryBloc>().add(
                      FilterByFileType(type),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: filteredNotes.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.description_outlined,
                  title: 'No notes found',
                  subtitle:
                      state.activeCategoryFilter != null ||
                          state.activeFileTypeFilter != null
                      ? 'No matching resources for the selected filters in ${course.code}.'
                      : 'No notes have been uploaded for ${course.code} yet.',
                  actionLabel:
                      state.activeCategoryFilter != null ||
                          state.activeFileTypeFilter != null
                      ? 'Clear Filters'
                      : null,
                  onAction:
                      state.activeCategoryFilter != null ||
                          state.activeFileTypeFilter != null
                      ? () {
                          final bloc = context.read<DirectoryBloc>();
                          bloc.add(const FilterByCategory(null));
                          bloc.add(const FilterByFileType(null));
                        }
                      : null,
                )
              : BlocBuilder<SavedBloc, SavedState>(
                  builder: (context, savedState) {
                    final savedIds = savedState is SavedLoaded
                        ? savedState.savedIds
                        : const <String>{};

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: filteredNotes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final note = filteredNotes[index];
                        return NoteCard(
                          note: note,
                          isSaved: savedIds.contains(note.id),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => NoteDetailScreen(note: note),
                              ),
                            );
                          },
                          onToggleSave: () => context.read<SavedBloc>().add(
                            ToggleSaveNote(note),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
