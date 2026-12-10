import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/note_model.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/note_repository.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../logic/directory/directory_bloc.dart';
import '../../logic/directory/directory_event.dart';
import '../../logic/notifications/notifications_cubit.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_snackbar.dart';
import '../widgets/common/content_sheet.dart';
import '../widgets/common/fade_slide_in.dart';
import '../widgets/common/hero_section.dart';
import '../widgets/note_card.dart';
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';

class UploadNoteScreen extends StatefulWidget {
  const UploadNoteScreen({super.key});

  /// Opens [UploadNoteScreen] if signed in, or shows a friendly sign-in prompt
  /// for guests.
  static Future<bool?> open(BuildContext context) async {
    final authState = context.read<AuthCubit>().state;
    if (authState is! Authenticated) {
      await showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        builder: (sheetContext) => const _GuestUploadPromptSheet(),
      );
      return false;
    }
    return Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const UploadNoteScreen()),
    );
  }

  @override
  State<UploadNoteScreen> createState() => _UploadNoteScreenState();
}

class _UploadNoteScreenState extends State<UploadNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedDepartment = AppConstants.departments.first;
  int? _selectedSemester = AppConstants.semesters.first;
  String _resourceType = 'Notes';
  int _selectedYear = DateTime.now().year;

  String? _pickedFileName;
  String? _pickedExtension;
  Uint8List? _pickedBytes;
  String? _fileError;
  bool _isUploading = false;

  static const _resourceTypes = ['Notes', 'Lecture Slides', 'Past Paper'];
  late final List<int> _years = List.generate(
    10,
    (index) => DateTime.now().year - index,
  );

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    setState(() => _fileError = null);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: AppConstants.allowedUploadExtensions,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final ext = (file.extension ?? '').toLowerCase();
      if (!AppConstants.allowedUploadExtensions.contains(ext)) {
        setState(() {
          _fileError =
              'Unsupported file type. Allowed: ${AppConstants.allowedUploadExtensions.join(', ').toUpperCase()}.';
        });
        return;
      }
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) {
        setState(() {
          _fileError =
              'Could not read file contents. Please choose another file.';
        });
        return;
      }
      if (bytes.length > AppConstants.maxUploadFileSizeBytes) {
        setState(() {
          _fileError =
              'File exceeds the 15 MB limit. Please select a smaller file.';
        });
        return;
      }
      setState(() {
        _pickedFileName = file.name;
        _pickedExtension = ext;
        _pickedBytes = bytes;
        _fileError = null;
        if (_titleController.text.trim().isEmpty) {
          final baseName = file.name.replaceAll(RegExp(r'\.[^.]+$'), '');
          _titleController.text = baseName.replaceAll(RegExp(r'[_-]+'), ' ');
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _fileError = 'Could not open file picker.');
      AppSnackBar.error(
        context,
        'Could not select file. Please try again.',
        aboveBottomNav: false,
      );
    }
  }

  void _removeFile() {
    setState(() {
      _pickedFileName = null;
      _pickedExtension = null;
      _pickedBytes = null;
      _fileError = null;
    });
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  String _extractPreview(Uint8List bytes, String ext) {
    if (ext == 'txt' || ext == 'md') {
      try {
        final decoded = utf8.decode(bytes, allowMalformed: true).trim();
        if (decoded.isNotEmpty) {
          return decoded.length > 1200
              ? '${decoded.substring(0, 1200)}...'
              : decoded;
        }
      } catch (_) {}
    }
    return 'Uploaded ${_pickedFileName ?? 'document'} (${_formatFileSize(bytes.length)}). Tap Download / Open below to view the full file.';
  }

  Future<void> _submit() async {
    final validForm = _formKey.currentState?.validate() ?? false;
    if (_pickedBytes == null || _pickedFileName == null) {
      setState(() => _fileError = 'Please choose a file to upload.');
    }
    if (!validForm || _pickedBytes == null || _pickedFileName == null) return;
    if (_selectedDepartment == null || _selectedSemester == null) {
      AppSnackBar.error(
        context,
        'Please select both a department and a semester.',
        aboveBottomNav: false,
      );
      return;
    }

    final authState = context.read<AuthCubit>().state;
    if (authState is! Authenticated) return;
    final user = authState.user;

    setState(() => _isUploading = true);
    try {
      final now = DateTime.now();
      final noteId = 'user_note_${now.microsecondsSinceEpoch}';
      final semesterId = 'sem_$_selectedSemester';
      final category = switch (_resourceType) {
        'Past Paper' => NoteCategory.pastPaper,
        'Lecture Slides' => NoteCategory.slides,
        _ => NoteCategory.note,
      };
      final fileType = NoteFileType.fromString(_pickedExtension ?? 'pdf');
      final subjectName = _subjectController.text.trim();
      final department = _selectedDepartment!;

      final repo = context.read<NoteRepository>();
      final courses = await repo.getCoursesBySemester(semesterId);
      final matchedCourse = courses.where(
        (c) =>
            c.name.toLowerCase() == subjectName.toLowerCase() ||
            c.department.toLowerCase() == department.toLowerCase(),
      );
      final courseId = matchedCourse.isNotEmpty
          ? matchedCourse.first.id
          : 'custom_${semesterId}_${department.toLowerCase().replaceAll(' ', '_')}';

      final note = NoteModel(
        id: noteId,
        courseId: courseId,
        semesterId: semesterId,
        courseCode: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        fileName: _pickedFileName!,
        fileType: fileType,
        category: category,
        fileSizeLabel: _formatFileSize(_pickedBytes!.length),
        authorName: user.fullName,
        uploadedAt: now,
        previewContent: _extractPreview(_pickedBytes!, _pickedExtension ?? ''),
        uploaderId: user.id,
        isUserUploaded: true,
        resourceType: _resourceType,
        year: category == NoteCategory.pastPaper ? _selectedYear : null,
        department: department,
        subjectName: subjectName,
      );

      await repo.uploadNote(note, _pickedBytes!);
      if (!mounted) return;

      context.read<DirectoryBloc>().add(const LoadDirectoryHome());
      await context.read<NotificationsCubit>().addNotification(
        userId: user.id,
        title: 'Note uploaded successfully',
        body: '"${note.title}" is now available in $department.',
        type: AppNotificationType.upload,
        noteId: note.id,
      );
      if (!mounted) return;

      AppSnackBar.success(context, 'Your note was uploaded');
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      AppSnackBar.error(
        context,
        'Upload failed. Please try again.',
        aboveBottomNav: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: HeroSection(
              assetPath: 'assets/images/section_bg_2.jpg',
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.xxl + AppSpacing.md,
              ),
              child: Row(
                children: [
                  const AppBackButton(onDarkHero: true),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Upload Notes',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.textPrimary,
                      ),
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
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: FadeSlideIn(
                    index: 0,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FilePickerBox(
                            fileName: _pickedFileName,
                            fileSize: _pickedBytes != null
                                ? _formatFileSize(_pickedBytes!.length)
                                : null,
                            extension: _pickedExtension,
                            errorText: _fileError,
                            onPick: _isUploading ? null : _pickFile,
                            onRemove: _isUploading ? null : _removeFile,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          TextFormField(
                            controller: _titleController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Title',
                              hintText: 'e.g. Week 5 Trees & Traversals Notes',
                              prefixIcon: Icon(Icons.title_rounded),
                            ),
                            validator: (value) =>
                                value == null || value.trim().length < 3
                                ? 'Enter a title (at least 3 characters)'
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _selectedDepartment,
                            decoration: const InputDecoration(
                              labelText: 'Department',
                              prefixIcon: Icon(Icons.account_balance_outlined),
                            ),
                            items: AppConstants.departments
                                .map(
                                  (dept) => DropdownMenuItem(
                                    value: dept,
                                    child: Text(dept),
                                  ),
                                )
                                .toList(),
                            onChanged: _isUploading
                                ? null
                                : (dept) => setState(
                                    () => _selectedDepartment = dept,
                                  ),
                            validator: (value) =>
                                value == null ? 'Select a department' : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _subjectController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Subject name',
                              hintText: 'e.g. Data Structures & Algorithms',
                              prefixIcon: Icon(Icons.menu_book_outlined),
                            ),
                            validator: (value) =>
                                value == null || value.trim().length < 2
                                ? 'Enter the subject name'
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            initialValue: _selectedSemester,
                            decoration: const InputDecoration(
                              labelText: 'Semester',
                              prefixIcon: Icon(Icons.school_outlined),
                            ),
                            items: AppConstants.semesters
                                .map(
                                  (sem) => DropdownMenuItem(
                                    value: sem,
                                    child: Text('Semester $sem'),
                                  ),
                                )
                                .toList(),
                            onChanged: _isUploading
                                ? null
                                : (sem) =>
                                      setState(() => _selectedSemester = sem),
                            validator: (value) =>
                                value == null ? 'Select a semester' : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _resourceType,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              prefixIcon: Icon(Icons.category_outlined),
                            ),
                            items: _resourceTypes
                                .map(
                                  (type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(type),
                                  ),
                                )
                                .toList(),
                            onChanged: _isUploading
                                ? null
                                : (value) {
                                    if (value != null) {
                                      setState(() => _resourceType = value);
                                    }
                                  },
                          ),
                          if (_resourceType == 'Past Paper') ...[
                            const SizedBox(height: AppSpacing.md),
                            DropdownButtonFormField<int>(
                              isExpanded: true,
                              initialValue: _selectedYear,
                              decoration: const InputDecoration(
                                labelText: 'Exam Year',
                                prefixIcon: Icon(Icons.calendar_today_outlined),
                              ),
                              items: _years
                                  .map(
                                    (year) => DropdownMenuItem(
                                      value: year,
                                      child: Text('$year'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _isUploading
                                  ? null
                                  : (value) {
                                      if (value != null) {
                                        setState(() => _selectedYear = value);
                                      }
                                    },
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _descriptionController,
                            maxLines: 3,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              hintText: 'Briefly describe what topics or exam years this covers.',
                              alignLabelWithHint: true,
                              prefixIcon: Icon(Icons.notes_rounded),
                            ),
                            validator: (value) =>
                                value == null || value.trim().length < 5
                                ? 'Enter a short description'
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _isUploading ? null : _submit,
                              icon: _isUploading
                                  ? SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: colors.onPrimary,
                                      ),
                                    )
                                  : const Icon(Icons.cloud_upload_outlined),
                              label: Text(
                                _isUploading ? 'Uploading...' : 'Upload Note',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _FilePickerBox extends StatelessWidget {
  const _FilePickerBox({
    required this.fileName,
    required this.fileSize,
    required this.extension,
    required this.errorText,
    required this.onPick,
    required this.onRemove,
  });

  final String? fileName;
  final String? fileSize;
  final String? extension;
  final String? errorText;
  final VoidCallback? onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasFile = fileName != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomPaint(
          painter: _DashedBorderPainter(
            color: errorText != null
                ? colors.error
                : (hasFile ? colors.primary : colors.outline),
            radius: AppSpacing.cardRadius,
          ),
          child: Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            child: InkWell(
              onTap: onPick,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: hasFile
                    ? Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: fileTypeColor(
                                NoteFileType.fromString(extension ?? 'pdf'),
                              ).withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.buttonRadius,
                              ),
                            ),
                            child: Icon(
                              fileTypeIcon(
                                NoteFileType.fromString(extension ?? 'pdf'),
                              ),
                              color: fileTypeColor(
                                NoteFileType.fromString(extension ?? 'pdf'),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fileName!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  '${(extension ?? '').toUpperCase()} · ${fileSize ?? ''}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove file',
                            onPressed: onRemove,
                            icon: Icon(
                              Icons.close_rounded,
                              color: colors.error,
                            ),
                          ),
                        ],
                      )
                    : SizedBox(
                        width: double.infinity,
                        child: Column(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.upload_file_rounded,
                                color: colors.primary,
                                size: 26,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Tap to choose a file',
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              'PDF, PPT, PPTX, DOC, DOCX, TXT, MD (max 15 MB)',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(
              errorText!,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
            ),
          ),
        ],
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashLength = 7.0;
    const gapLength = 5.0;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}

class _GuestUploadPromptSheet extends StatelessWidget {
  const _GuestUploadPromptSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colors.outlineVariant,
              borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.cloud_upload_outlined,
              color: colors.primary,
              size: 28,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Sign in to upload notes',
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Use your @numl.edu.pk account to share notes, slides, and past papers with NUML students.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LoginScreen(allowBack: true),
                  ),
                );
              },
              child: const Text('Sign in'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RegisterScreen(allowBack: true),
                  ),
                );
              },
              child: const Text('Create NUML account'),
            ),
          ),
        ],
      ),
    );
  }
}
