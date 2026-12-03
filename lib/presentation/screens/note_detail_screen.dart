import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../data/models/note_model.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_event.dart';
import '../../logic/saved/saved_state.dart';
import '../widgets/note_card.dart';

/// Displays full metadata, in-app document preview, bookmark toggle, and download action.
class NoteDetailScreen extends StatelessWidget {
  const NoteDetailScreen({
    super.key,
    required this.note,
  });

  final NoteModel note;

  String _formatSemesterLabel(String semesterId) {
    final match = RegExp(r'sem_(\d+)').firstMatch(semesterId);
    if (match != null) {
      return 'Semester ${match.group(1)}';
    }
    return semesterId;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final badgeColor = fileTypeColor(note.fileType);
    final formattedDate = DateFormat.yMMMd().format(note.uploadedAt);

    return Scaffold(
      appBar: AppBar(
        title: Text(note.courseCode.isNotEmpty ? note.courseCode : 'Note Details'),
        actions: [
          BlocBuilder<SavedBloc, SavedState>(
            builder: (context, savedState) {
              final isSaved =
                  savedState is SavedLoaded && savedState.isSaved(note.id);
              return IconButton(
                onPressed: () {
                  context.read<SavedBloc>().add(ToggleSaveNote(note));
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          isSaved
                              ? 'Removed "${note.title}" from Saved'
                              : 'Saved "${note.title}" for offline access',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                },
                tooltip: isSaved ? 'Remove from Saved' : 'Save note',
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved ? colorScheme.primary : null,
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Header tags
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      fileTypeIcon(note.fileType),
                      size: 16,
                      color: badgeColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      note.fileType.label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: badgeColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (note.category == NoteCategory.pastPaper)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Past Paper',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onTertiaryContainer,
                    ),
                  ),
                ),
              if (note.courseCode.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    note.courseCode,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _formatSemesterLabel(note.semesterId),
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Title & description
          Text(
            note.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            note.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),

          // Metadata card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _MetadataRow(
                    icon: Icons.person_outline_rounded,
                    label: 'Author',
                    value: note.authorName,
                  ),
                  const Divider(height: 20),
                  _MetadataRow(
                    icon: Icons.insert_drive_file_outlined,
                    label: 'File Name',
                    value: note.fileName,
                  ),
                  const Divider(height: 20),
                  _MetadataRow(
                    icon: Icons.sd_storage_outlined,
                    label: 'File Size',
                    value: note.fileSizeLabel,
                  ),
                  const Divider(height: 20),
                  _MetadataRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Uploaded',
                    value: formattedDate,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // In-app Document Preview
          Row(
            children: [
              Icon(
                Icons.preview_rounded,
                size: 20,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Document Preview',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SelectableText(
                note.previewContent.isNotEmpty
                    ? note.previewContent
                    : 'Preview not available for this file.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                  fontFamily: note.fileType == NoteFileType.md
                      ? 'monospace'
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            border: Border(
              top: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: BlocBuilder<SavedBloc, SavedState>(
                  builder: (context, savedState) {
                    final isSaved =
                        savedState is SavedLoaded && savedState.isSaved(note.id);
                    return OutlinedButton.icon(
                      onPressed: () {
                        context.read<SavedBloc>().add(ToggleSaveNote(note));
                      },
                      icon: Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                      ),
                      label: Text(isSaved ? 'Saved' : 'Save'),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            'Opening ${note.fileName} (${note.fileSizeLabel})...',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                  },
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Download / Open'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
