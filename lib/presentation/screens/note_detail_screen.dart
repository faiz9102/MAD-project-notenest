import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/note_model.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_event.dart';
import '../../logic/saved/saved_state.dart';
import '../widgets/note_card.dart';
import '../widgets/common/backdrop_image.dart';

class NoteDetailScreen extends StatelessWidget {
  const NoteDetailScreen({super.key, required this.note});

  final NoteModel note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final savedState = context.watch<SavedBloc>().state;
    final isSaved = savedState is SavedLoaded && savedState.isSaved(note.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildHeroAppBar(context),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            sliver: SliverList.list(
              children: [
                Text(
                  note.description.isEmpty
                      ? 'A resource shared to support your studies.'
                      : note.description,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                _DetailSection(
                  title: 'File information',
                  icon: Icons.info_outline_rounded,
                  child: _FileInfo(note: note),
                ),
                const SizedBox(height: AppSpacing.lg),
                _DetailSection(
                  title: 'Document preview',
                  icon: Icons.preview_rounded,
                  child: _PreviewCard(note: note),
                ),
                const SizedBox(height: AppSpacing.lg),
                _DetailSection(
                  title: 'Ratings & reviews',
                  icon: Icons.star_outline_rounded,
                  child: const _NoReviewsCard(),
                ),
                const SizedBox(height: AppSpacing.lg),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.person_outline_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(note.authorName),
                    subtitle: const Text('Shared by a NUML student'),
                    trailing: const Icon(Icons.verified_outlined),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: OutlinedButton.icon(
            onPressed: () =>
                context.read<SavedBloc>().add(ToggleSaveNote(note)),
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isSaved ? AppColors.highlight : null,
            ),
            label: Text(isSaved ? 'Saved' : 'Bookmark this resource'),
          ),
        ),
      ),
    );
  }

  SliverAppBar _buildHeroAppBar(BuildContext context) => SliverAppBar(
    expandedHeight: 330,
    pinned: true,
    stretch: true,
    backgroundColor: AppColors.background,
    foregroundColor: AppColors.textPrimary,
    title: Text(note.courseCode.isEmpty ? 'Note details' : note.courseCode),
    flexibleSpace: FlexibleSpaceBar(
      background: BackdropImage(
        assetPath: 'assets/images/section_bg_1.jpg',
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              72,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: _NoteHeroContent(note: note),
          ),
        ),
      ),
    ),
    actions: [
      BlocBuilder<SavedBloc, SavedState>(
        builder: (context, savedState) {
          final isSaved =
              savedState is SavedLoaded && savedState.isSaved(note.id);
          return IconButton(
            tooltip: isSaved ? 'Remove bookmark' : 'Bookmark note',
            onPressed: () =>
                context.read<SavedBloc>().add(ToggleSaveNote(note)),
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isSaved ? AppColors.darkHighlight : AppColors.white,
            ),
          );
        },
      ),
    ],
  );
}

class _NoteHeroContent extends StatelessWidget {
  const _NoteHeroContent({required this.note});

  final NoteModel note;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Hero(
        tag: 'note-file-${note.id}',
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: fileTypeColor(note.fileType).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
            ),
            child: Icon(
              fileTypeIcon(note.fileType),
              color: fileTypeColor(note.fileType),
            ),
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(
        note.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(color: AppColors.textPrimary),
      ),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xxs,
        children: [
          if (note.courseCode.isNotEmpty) _HeroPill(label: note.courseCode),
          _HeroPill(label: note.authorName),
          if (note.category == NoteCategory.pastPaper)
            _HeroPill(label: 'Past Paper'),
        ],
      ),
    ],
  );
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.xs,
      vertical: AppSpacing.xxs,
    ),
    decoration: BoxDecoration(
      color: AppColors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: AppColors.white, fontWeight: FontWeight.w600),
    ),
  );
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      child,
    ],
  );
}

class _FileInfo extends StatelessWidget {
  const _FileInfo({required this.note});

  final NoteModel note;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.description_outlined,
            label: 'File type',
            value: note.fileType.label,
          ),
          const Divider(height: AppSpacing.xl),
          _InfoRow(
            icon: Icons.insert_drive_file_outlined,
            label: 'File name',
            value: note.fileName,
          ),
          const Divider(height: AppSpacing.xl),
          _InfoRow(
            icon: Icons.sd_storage_outlined,
            label: 'File size',
            value: note.fileSizeLabel,
          ),
          const Divider(height: AppSpacing.xl),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Uploaded',
            value: DateFormat.yMMMd().format(note.uploadedAt),
          ),
        ],
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        icon,
        size: 18,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: AppSpacing.xs),
      Text(
        label,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.end,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.note});

  final NoteModel note;

  @override
  Widget build(BuildContext context) => Card(
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: SelectableText(
        note.previewContent.isNotEmpty
            ? note.previewContent
            : 'Preview not available for this file.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          height: 1.6,
          fontFamily: note.fileType == NoteFileType.md ? 'monospace' : null,
        ),
      ),
    ),
  );
}

class _NoReviewsCard extends StatelessWidget {
  const _NoReviewsCard();

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Icon(Icons.star_outline_rounded, size: 34, color: AppColors.accent),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'No ratings yet. Be the first to share how this resource helped.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    ),
  );
}
