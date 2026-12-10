import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/note_model.dart';
import '../../data/repositories/note_repository.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../logic/directory/directory_bloc.dart';
import '../../logic/directory/directory_event.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_event.dart';
import '../../logic/saved/saved_state.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_snackbar.dart';
import '../widgets/common/content_sheet.dart';
import '../widgets/common/fade_slide_in.dart';
import '../widgets/common/hero_section.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/note_card.dart';
import 'note_detail_screen.dart';
import 'upload_note_screen.dart';

class MyUploadsScreen extends StatefulWidget {
  const MyUploadsScreen({super.key});

  @override
  State<MyUploadsScreen> createState() => _MyUploadsScreenState();
}

class _MyUploadsScreenState extends State<MyUploadsScreen> {
  List<NoteModel> _uploads = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final authState = context.read<AuthCubit>().state;
    if (authState is! Authenticated) {
      setState(() {
        _uploads = const [];
        _isLoading = false;
      });
      return;
    }
    setState(() => _isLoading = true);
    final items = await context.read<NoteRepository>().getUserUploads(
      authState.user.id,
    );
    if (!mounted) return;
    setState(() {
      _uploads = items;
      _isLoading = false;
    });
  }

  Future<void> _uploadNew() async {
    final uploaded = await UploadNoteScreen.open(context);
    if (uploaded == true && mounted) {
      await _load();
    }
  }

  Future<void> _editNote(NoteModel note) async {
    final titleCtrl = TextEditingController(text: note.title);
    final descCtrl = TextEditingController(text: note.description);
    final formKey = GlobalKey<FormState>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(sheetCtx).bottom,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppBackButton(
                    onDarkHero: false,
                    onPressed: () => Navigator.of(sheetCtx).pop(false),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Edit upload',
                    style: Theme.of(sheetCtx).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    v == null || v.trim().length < 3 ? 'Enter a title' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (v) => v == null || v.trim().length < 5
                    ? 'Enter a description'
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.of(sheetCtx).pop(true);
                    }
                  },
                  child: const Text('Save changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true && mounted) {
      final updated = note.copyWith(
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
      );
      await context.read<NoteRepository>().updateUserNote(updated);
      if (!mounted) return;
      context.read<DirectoryBloc>().add(const LoadDirectoryHome());
      AppSnackBar.success(context, 'Upload updated', aboveBottomNav: false);
      await _load();
    }

    titleCtrl.dispose();
    descCtrl.dispose();
  }

  Future<void> _deleteNote(NoteModel note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete upload?'),
        content: Text(
          'Remove "${note.title}" from NoteNest? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogCtx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<NoteRepository>().deleteUserNote(note.id);
    if (!mounted) return;
    context.read<DirectoryBloc>().add(const LoadDirectoryHome());
    context.read<SavedBloc>().add(const LoadSavedNotes());
    AppSnackBar.info(context, 'Deleted "${note.title}"', aboveBottomNav: false);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final savedState = context.watch<SavedBloc>().state;
    final savedIds = savedState is SavedLoaded
        ? savedState.savedIds
        : const <String>{};

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                            'My Uploads',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: _uploadNew,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Upload'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      '${_uploads.length} ${_uploads.length == 1 ? 'resource' : 'resources'} shared with NUML',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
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
                  AppSpacing.xxl,
                ),
                child: _isLoading
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : _uploads.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.cloud_upload_outlined,
                        title: 'No uploads yet',
                        subtitle: 'Share your lecture notes, slides, or past papers to help fellow NUML students.',
                        actionLabel: 'Upload your first note',
                        onAction: _uploadNew,
                      )
                    : Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppSpacing.maxContentWidth,
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < _uploads.length; i++) ...[
                                FadeSlideIn(
                                  index: i,
                                  child: Column(
                                    children: [
                                      NoteCard(
                                        note: _uploads[i],
                                        isSaved: savedIds.contains(
                                          _uploads[i].id,
                                        ),
                                        showUploadedByYouTag: true,
                                        onTap: () => Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => NoteDetailScreen(
                                              note: _uploads[i],
                                            ),
                                          ),
                                        ),
                                        onToggleSave: () => context
                                            .read<SavedBloc>()
                                            .add(ToggleSaveNote(_uploads[i])),
                                      ),
                                      const SizedBox(height: AppSpacing.xxs),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TextButton.icon(
                                            onPressed: () =>
                                                _editNote(_uploads[i]),
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              size: 16,
                                            ),
                                            label: const Text('Edit'),
                                          ),
                                          const SizedBox(width: AppSpacing.xs),
                                          TextButton.icon(
                                            onPressed: () =>
                                                _deleteNote(_uploads[i]),
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  theme.colorScheme.error,
                                            ),
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 16,
                                            ),
                                            label: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (i < _uploads.length - 1)
                                  const SizedBox(height: AppSpacing.sm),
                              ],
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
