import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/note_model.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_event.dart';
import '../../logic/saved/saved_state.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_snackbar.dart';
import '../widgets/common/content_sheet.dart';
import '../widgets/common/hero_section.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/note_card.dart';
import 'note_detail_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.onBrowseDirectory,
    this.onBackToExplore,
  });

  final VoidCallback onBrowseDirectory;
  final VoidCallback? onBackToExplore;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final TextEditingController _filterController = TextEditingController();
  String _query = '';
  NoteCategory? _categoryFilter;

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  List<NoteModel> _filterNotes(List<NoteModel> notes) {
    final trimmed = _query.trim().toLowerCase();
    return notes.where((note) {
      if (_categoryFilter != null && note.category != _categoryFilter) {
        return false;
      }
      if (trimmed.isEmpty) return true;
      return note.title.toLowerCase().contains(trimmed) ||
          note.courseCode.toLowerCase().contains(trimmed) ||
          note.description.toLowerCase().contains(trimmed) ||
          note.authorName.toLowerCase().contains(trimmed);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthCubit>().state;
    final currentUserId = authState is Authenticated ? authState.user.id : null;

    return Scaffold(
      body: Column(
        children: [
          HeroSection(
            assetPath: 'assets/images/section_bg_1.jpg',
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
                  onPressed: widget.onBackToExplore,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Saved Notes',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Your bookmarked offline study materials',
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
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: BlocBuilder<SavedBloc, SavedState>(
                    builder: (context, state) {
                      if (state is SavedLoading || state is SavedInitial) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (state is SavedError) {
                        return EmptyStateWidget(
                          icon: Icons.error_outline_rounded,
                          title: 'Could not load saved notes',
                          subtitle: state.message,
                          actionLabel: 'Retry',
                          onAction: () => context.read<SavedBloc>().add(
                            const LoadSavedNotes(),
                          ),
                        );
                      }
                      final loaded = state as SavedLoaded;
                      if (loaded.notes.isEmpty) {
                        return EmptyStateWidget(
                          icon: Icons.bookmark_border_rounded,
                          title: 'No saved notes yet',
                          subtitle: 'Bookmark lecture slides and study guides from Explore or Directory to access them quickly offline.',
                          actionLabel: 'Browse Directory',
                          onAction: widget.onBrowseDirectory,
                        );
                      }

                      final filteredNotes = _filterNotes(loaded.notes);
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.md,
                              AppSpacing.lg,
                              AppSpacing.xs,
                            ),
                            child: TextField(
                              controller: _filterController,
                              onChanged: (value) =>
                                  setState(() => _query = value),
                              decoration: InputDecoration(
                                hintText: 'Filter saved notes...',
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: _query.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Clear filter',
                                        icon: const Icon(Icons.close_rounded),
                                        onPressed: () {
                                          _filterController.clear();
                                          setState(() => _query = '');
                                        },
                                      ),
                              ),
                            ),
                          ),
                          CategoryFilterBar(
                            selectedCategory: _categoryFilter,
                            onSelected: (category) =>
                                setState(() => _categoryFilter = category),
                          ),
                          Expanded(
                            child: filteredNotes.isEmpty
                                ? EmptyStateWidget(
                                    icon: Icons.search_off_rounded,
                                    title: 'No matching saved notes',
                                    subtitle: _query.isNotEmpty
                                        ? 'No saved notes match "$_query".'
                                        : 'No saved ${_categoryFilter?.label.toLowerCase() ?? 'items'} found.',
                                  )
                                : RefreshIndicator(
                                    onRefresh: () async {
                                      context.read<SavedBloc>().add(
                                        const LoadSavedNotes(),
                                      );
                                    },
                                    child: ListView.separated(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      padding: const EdgeInsets.fromLTRB(
                                        AppSpacing.lg,
                                        AppSpacing.sm,
                                        AppSpacing.lg,
                                        AppSpacing.floatingNavBottomPadding,
                                      ),
                                      itemCount: filteredNotes.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: AppSpacing.sm),
                                      itemBuilder: (context, index) {
                                        final note = filteredNotes[index];
                                        return Dismissible(
                                          key: ValueKey('saved_${note.id}'),
                                          direction:
                                              DismissDirection.endToStart,
                                          background: Container(
                                            alignment: Alignment.centerRight,
                                            padding: const EdgeInsets.only(
                                              right: AppSpacing.lg,
                                            ),
                                            decoration: BoxDecoration(
                                              color: theme.colorScheme.error,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppSpacing.cardRadius,
                                                  ),
                                            ),
                                            child: const Icon(
                                              Icons.delete_outline_rounded,
                                              color: AppColors.white,
                                            ),
                                          ),
                                          onDismissed: (_) {
                                            context.read<SavedBloc>().add(
                                              RemoveSavedNote(note.id),
                                            );
                                            AppSnackBar.info(
                                              context,
                                              'Removed "${note.title}" from Saved',
                                            );
                                          },
                                          child: NoteCard(
                                            note: note,
                                            isSaved: true,
                                            showUploadedByYouTag:
                                                note.isUserUploaded &&
                                                (currentUserId == null ||
                                                    note.uploaderId ==
                                                        currentUserId),
                                            onTap: () => Navigator.of(context)
                                                .push(
                                                  MaterialPageRoute<void>(
                                                    builder: (_) =>
                                                        NoteDetailScreen(
                                                          note: note,
                                                        ),
                                                  ),
                                                ),
                                            onToggleSave: () {
                                              context.read<SavedBloc>().add(
                                                ToggleSaveNote(note),
                                              );
                                              AppSnackBar.info(
                                                context,
                                                'Removed "${note.title}" from Saved',
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
