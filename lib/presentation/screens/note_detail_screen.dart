import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/file_opener.dart';
import '../../core/utils/seed_document_builder.dart';
import '../../data/models/note_model.dart';
import '../../data/repositories/note_repository.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_event.dart';
import '../../logic/saved/saved_state.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_snackbar.dart';
import '../widgets/common/content_sheet.dart';
import '../widgets/common/hero_section.dart';
import '../widgets/note_card.dart';

class NoteDetailScreen extends StatefulWidget {
  const NoteDetailScreen({super.key, required this.note});

  final NoteModel note;

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  bool _isDownloading = false;

  NoteModel get note => widget.note;

  void _toggleBookmark(bool isSaved) {
    context.read<SavedBloc>().add(ToggleSaveNote(note));
    if (isSaved) {
      AppSnackBar.info(
        context,
        'Removed "${note.title}" from Saved',
        aboveBottomNav: false,
      );
    } else {
      AppSnackBar.success(
        context,
        'Saved "${note.title}" for quick access',
        aboveBottomNav: false,
      );
    }
  }

  Future<void> _downloadDocument() async {
    setState(() => _isDownloading = true);
    try {
      var bytes = await context.read<NoteRepository>().getUploadedFileBytes(
        note.id,
      );
      bytes ??= buildSeedNoteBytes(note);
      if (!mounted) return;

      final message = await openOrDownloadFile(
        bytes: bytes,
        fileName: note.fileName,
      );
      if (!mounted) return;
      if (message == null) {
        AppSnackBar.success(
          context,
          'Downloaded ${note.fileName}',
          aboveBottomNav: false,
        );
      } else {
        AppSnackBar.info(context, message, aboveBottomNav: false);
      }
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.error(
        context,
        'Could not download ${note.fileName}',
        aboveBottomNav: false,
      );
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final savedState = context.watch<SavedBloc>().state;
    final isSaved = savedState is SavedLoaded && savedState.isSaved(note.id);
    final authState = context.watch<AuthCubit>().state;
    final currentUserId = authState is Authenticated ? authState.user.id : null;
    final isOwnUpload =
        note.isUserUploaded &&
        (currentUserId == null || note.uploaderId == currentUserId);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: HeroSection(
              assetPath: 'assets/images/section_bg_1.jpg',
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.xxl + AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppBackButton(onDarkHero: true),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          note.subjectName.isNotEmpty
                              ? note.subjectName
                              : 'Note details',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: isSaved ? 'Remove bookmark' : 'Bookmark note',
                        onPressed: () => _toggleBookmark(isSaved),
                        icon: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isSaved
                              ? AppColors.secondaryAccent
                              : AppColors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _NoteHeroContent(note: note, isOwnUpload: isOwnUpload),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ContentSheet(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailSection(
                        title: 'Description',
                        icon: Icons.notes_rounded,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Text(
                              note.description.isEmpty
                                  ? 'A resource shared to support your studies.'
                                  : note.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.55,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _DetailSection(
                        title: 'File information',
                        icon: Icons.info_outline_rounded,
                        child: _FileInfo(note: note),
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
                          subtitle: Text(
                            isOwnUpload
                                ? 'Uploaded by you · NUML'
                                : 'Shared by a NUML student',
                          ),
                          trailing: const Icon(Icons.verified_outlined),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: FilledButton.icon(
                  onPressed: _isDownloading ? null : _downloadDocument,
                  icon: _isDownloading
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.colorScheme.onPrimary,
                          ),
                        )
                      : const Icon(Icons.download_rounded),
                  label: Text(_isDownloading ? 'Downloading...' : 'Download'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: () => _toggleBookmark(isSaved),
                  icon: Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: isSaved ? AppColors.highlight : null,
                  ),
                  label: Text(isSaved ? 'Saved' : 'Bookmark'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteHeroContent extends StatelessWidget {
  const _NoteHeroContent({required this.note, required this.isOwnUpload});

  final NoteModel note;
  final bool isOwnUpload;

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
          if (isOwnUpload)
            const _HeroPill(
              label: 'Uploaded by you',
              backgroundColor: AppColors.snackbarSuccess,
            ),
          if (note.department.isNotEmpty) _HeroPill(label: note.department),
          if (note.subjectName.isNotEmpty) _HeroPill(label: note.subjectName),
          _HeroPill(label: note.authorName),
          if (note.category == NoteCategory.pastPaper)
            _HeroPill(
              label: note.year != null
                  ? 'Past Paper · ${note.year}'
                  : 'Past Paper',
            ),
        ],
      ),
    ],
  );
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label, this.backgroundColor});

  final String label;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.xs,
      vertical: AppSpacing.xxs,
    ),
    decoration: BoxDecoration(
      color: backgroundColor ?? AppColors.white.withValues(alpha: 0.18),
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
