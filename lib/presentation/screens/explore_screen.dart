import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/note_model.dart';
import '../../logic/directory/directory_bloc.dart';
import '../../logic/directory/directory_event.dart';
import '../../logic/directory/directory_state.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_event.dart';
import '../../logic/saved/saved_state.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/note_card.dart';
import 'note_detail_screen.dart';

/// Explore tab: greeting header, live search, quick-jump semesters, and recent notes.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.onOpenDirectoryTab,
  });

  final VoidCallback onOpenDirectoryTab;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openNoteDetail(NoteModel note) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NoteDetailScreen(note: note),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 20,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 10),
            const Text(AppConstants.appName),
          ],
        ),
      ),
      body: BlocBuilder<DirectoryBloc, DirectoryState>(
        builder: (context, dirState) {
          final isSearching = dirState.searchQuery.isNotEmpty;
          final displayedNotes = isSearching
              ? dirState.filteredSearchResults
              : dirState.filteredRecentNotes;

          return BlocBuilder<SavedBloc, SavedState>(
            builder: (context, savedState) {
              final savedIds = savedState is SavedLoaded
                  ? savedState.savedIds
                  : const <String>{};

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<DirectoryBloc>().add(const LoadDirectoryHome());
                },
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Discover Academic Notes',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Search lecture slides, study guides, and course summaries.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _searchController,
                              onChanged: (value) {
                                setState(() {});
                                context
                                    .read<DirectoryBloc>()
                                    .add(SearchNotes(value));
                              },
                              decoration: InputDecoration(
                                hintText: 'Search by title, course code, or author...',
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        tooltip: 'Clear search',
                                        icon: const Icon(Icons.close_rounded),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {});
                                          context
                                              .read<DirectoryBloc>()
                                              .add(const SearchNotes(''));
                                        },
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (!isSearching && dirState.semesters.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Quick Jump',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  context
                                      .read<DirectoryBloc>()
                                      .add(const ResetDirectoryToRoot());
                                  widget.onOpenDirectoryTab();
                                },
                                child: const Text('View All'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 42,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: dirState.semesters.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final semester = dirState.semesters[index];
                              return ActionChip(
                                avatar: CircleAvatar(
                                  backgroundColor: colorScheme.primaryContainer,
                                  child: Text(
                                    '${semester.number}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                                label: Text(semester.displayLabel),
                                onPressed: () {
                                  context
                                      .read<DirectoryBloc>()
                                      .add(SelectSemester(semester));
                                  widget.onOpenDirectoryTab();
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ],

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
                        child: Text(
                          isSearching
                              ? 'Search Results (${displayedNotes.length})'
                              : 'Recent Notes',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: CategoryFilterBar(
                          selectedCategory: dirState.activeCategoryFilter,
                          onSelected: (category) => context
                              .read<DirectoryBloc>()
                              .add(FilterByCategory(category)),
                        ),
                      ),
                    ),

                    if (dirState.isLoading && displayedNotes.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (dirState.errorMessage != null &&
                        displayedNotes.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyStateWidget(
                          icon: Icons.error_outline_rounded,
                          title: 'Unable to load notes',
                          subtitle: dirState.errorMessage!,
                          actionLabel: 'Retry',
                          onAction: () => context
                              .read<DirectoryBloc>()
                              .add(const LoadDirectoryHome()),
                        ),
                      )
                    else if (displayedNotes.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyStateWidget(
                          icon: Icons.search_off_rounded,
                          title: isSearching
                              ? 'No matching notes'
                              : 'No recent notes yet',
                          subtitle: isSearching
                              ? 'Try another keyword, course code, or author name.'
                              : 'Notes uploaded for your courses will appear here.',
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        sliver: SliverList.separated(
                          itemCount: displayedNotes.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final note = displayedNotes[index];
                            return NoteCard(
                              note: note,
                              isSaved: savedIds.contains(note.id),
                              onTap: () => _openNoteDetail(note),
                              onToggleSave: () => context
                                  .read<SavedBloc>()
                                  .add(ToggleSaveNote(note)),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
