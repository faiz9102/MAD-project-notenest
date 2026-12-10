import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/course_model.dart';
import '../../data/models/note_model.dart';
import '../../data/models/semester_model.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../logic/directory/directory_bloc.dart';
import '../../logic/directory/directory_event.dart';
import '../../logic/directory/directory_state.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_event.dart';
import '../../logic/saved/saved_state.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_snackbar.dart';
import '../widgets/common/content_sheet.dart';
import '../widgets/common/department_filter_dropdown.dart';
import '../widgets/common/hero_section.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/note_card.dart';
import '../widgets/semester_card.dart';
import 'note_detail_screen.dart';

/// Directory tab: 3-level drill-down (Semesters -> Courses -> Notes).
class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key, this.onBackToExplore});

  final VoidCallback? onBackToExplore;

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

  void _handleBack(DirectoryState state) {
    if (state.selectedSemester != null) {
      context.read<DirectoryBloc>().add(const NavigateBackInDirectory());
    } else {
      widget.onBackToExplore?.call();
    }
  }

  void _toggleBookmark(NoteModel note, bool wasSaved) {
    context.read<SavedBloc>().add(ToggleSaveNote(note));
    if (wasSaved) {
      AppSnackBar.info(context, 'Removed "${note.title}" from Saved');
    } else {
      AppSnackBar.success(context, 'Saved "${note.title}" for quick access');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DirectoryBloc, DirectoryState>(
      builder: (context, state) {
        final canNavigateUp = state.selectedSemester != null;
        final theme = Theme.of(context);

        return Scaffold(
          body: Column(
            children: [
              HeroSection(
                assetPath: 'assets/images/section_bg_2.jpg',
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xs,
                  AppSpacing.lg,
                  AppSpacing.xxl + AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    AppBackButton(
                      onDarkHero: true,
                      onPressed: () => _handleBack(state),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _appBarTitle(state),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            canNavigateUp
                                ? 'NUML Course Directory'
                                : 'Browse by semester & course',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ContentSheet(
                  child: Column(
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppSpacing.maxContentWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.md,
                              AppSpacing.lg,
                              AppSpacing.sm,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: (value) {
                                      setState(() {});
                                      context.read<DirectoryBloc>().add(
                                        SearchNotes(value),
                                      );
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'Search notes, subjects...',
                                      prefixIcon: const Icon(
                                        Icons.search_rounded,
                                      ),
                                      suffixIcon: _searchController.text.isEmpty
                                          ? null
                                          : IconButton(
                                              tooltip: 'Clear search',
                                              onPressed: () {
                                                _searchController.clear();
                                                context
                                                    .read<DirectoryBloc>()
                                                    .add(const SearchNotes(''));
                                                setState(() {});
                                              },
                                              icon: const Icon(
                                                Icons.close_rounded,
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  flex: 4,
                                  child: DepartmentFilterDropdown(
                                    selectedDepartment:
                                        state.activeDepartmentFilter,
                                    onChanged: (dept) => context
                                        .read<DirectoryBloc>()
                                        .add(FilterByDepartment(dept)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (canNavigateUp) _BreadcrumbBar(state: state),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppSpacing.maxContentWidth,
                            ),
                            child: AnimatedSwitcher(
                              duration: AppMotion.normal,
                              child: _buildLevelContent(context, state),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _appBarTitle(DirectoryState state) {
    if (state.selectedCourse != null) {
      return state.selectedCourse!.name;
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

    final authState = context.watch<AuthCubit>().state;
    final currentUserId = authState is Authenticated ? authState.user.id : null;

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
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              AppSpacing.floatingNavBottomPadding,
            ),
            itemCount: notes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final note = notes[index];
              final isSaved = savedIds.contains(note.id);
              return NoteCard(
                note: note,
                isSaved: isSaved,
                showUploadedByYouTag:
                    note.isUserUploaded &&
                    (currentUserId == null || note.uploaderId == currentUserId),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NoteDetailScreen(note: note),
                  ),
                ),
                onToggleSave: () => _toggleBookmark(note, isSaved),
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
        currentUserId: currentUserId,
        onToggleBookmark: _toggleBookmark,
      );
    }

    // Level 2: Courses for selected semester
    if (state.selectedSemester != null) {
      return _CoursesLevel(
        key: ValueKey('courses_${state.selectedSemester!.id}'),
        semester: state.selectedSemester!,
        courses: state.filteredCourses,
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
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      course.name,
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
      padding: const EdgeInsets.fromLTRB(
        16,
        12,
        16,
        AppSpacing.floatingNavBottomPadding,
      ),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 175,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.12,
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
      padding: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        AppSpacing.floatingNavBottomPadding,
      ),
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
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.buttonRadius,
                      ),
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 20,
                      color: colorScheme.onPrimaryContainer,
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
  const _CourseNotesLevel({
    super.key,
    required this.state,
    required this.currentUserId,
    required this.onToggleBookmark,
  });

  final DirectoryState state;
  final String? currentUserId;
  final void Function(NoteModel note, bool wasSaved) onToggleBookmark;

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
        Expanded(
          child: filteredNotes.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.folder_off_outlined,
                  title: state.activeCategoryFilter != null
                      ? 'No ${state.activeCategoryFilter!.label.toLowerCase()} yet'
                      : 'No notes yet',
                  subtitle: state.activeCategoryFilter != null
                      ? 'Try clearing your filter or be the first to upload for ${course.name}.'
                      : 'No study resources have been uploaded for ${course.name} yet.',
                  actionLabel: state.activeCategoryFilter != null
                      ? 'Clear filters'
                      : null,
                  onAction: state.activeCategoryFilter != null
                      ? () => context.read<DirectoryBloc>().add(
                          const FilterByCategory(null),
                        )
                      : null,
                )
              : BlocBuilder<SavedBloc, SavedState>(
                  builder: (context, savedState) {
                    final savedIds = savedState is SavedLoaded
                        ? savedState.savedIds
                        : const <String>{};

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        AppSpacing.floatingNavBottomPadding,
                      ),
                      itemCount: filteredNotes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final note = filteredNotes[index];
                        final isSaved = savedIds.contains(note.id);
                        return NoteCard(
                          note: note,
                          isSaved: isSaved,
                          showUploadedByYouTag:
                              note.isUserUploaded &&
                              (currentUserId == null ||
                                  note.uploaderId == currentUserId),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => NoteDetailScreen(note: note),
                              ),
                            );
                          },
                          onToggleSave: () => onToggleBookmark(note, isSaved),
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
