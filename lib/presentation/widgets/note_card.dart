import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/note_model.dart';
import 'common/animated_pressable.dart';

/// Returns a distinct accent color for each [NoteFileType].
Color fileTypeColor(NoteFileType type) {
  switch (type) {
    case NoteFileType.pdf:
      return AppColors.pdf;
    case NoteFileType.pptx:
      return AppColors.pptx;
    case NoteFileType.docx:
      return AppColors.docx;
    case NoteFileType.md:
      return AppColors.markdown;
  }
}

/// Returns an appropriate icon for each [NoteFileType].
IconData fileTypeIcon(NoteFileType type) {
  switch (type) {
    case NoteFileType.pdf:
      return Icons.picture_as_pdf_rounded;
    case NoteFileType.pptx:
      return Icons.slideshow_rounded;
    case NoteFileType.docx:
      return Icons.description_rounded;
    case NoteFileType.md:
      return Icons.article_rounded;
  }
}

/// Reusable card displaying a single academic note with a visual document
/// content thumbnail, title, department, file type, upload date, and bookmark.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
    this.showUploadedByYouTag = false,
  });

  final NoteModel note;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;
  final bool showUploadedByYouTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final badgeColor = fileTypeColor(note.fileType);

    return AnimatedPressable(
      semanticLabel: 'Open note ${note.title}',
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Hero(
                tag: 'note-file-${note.id}',
                child: Material(
                  color: Colors.transparent,
                  child: _DocumentContentGraphic(
                    note: note,
                    accentColor: badgeColor,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (note.department.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer.withValues(
                                alpha: 0.65,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.tightRadius,
                              ),
                            ),
                            child: Text(
                              note.department,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.tightRadius,
                            ),
                          ),
                          child: Text(
                            note.fileType.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: badgeColor,
                            ),
                          ),
                        ),
                        if (note.category == NoteCategory.pastPaper)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.tightRadius,
                              ),
                            ),
                            child: Text(
                              'Past Paper',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                        if (showUploadedByYouTag)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.snackbarSuccess.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.tightRadius,
                              ),
                            ),
                            child: Text(
                              'Uploaded by you',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.snackbarSuccess,
                              ),
                            ),
                          ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              DateFormat.MMMd().format(note.uploadedAt),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xxs),
              SizedBox(
                width: 40,
                height: 40,
                child: IconButton(
                  onPressed: onToggleSave,
                  tooltip: isSaved ? 'Remove from Saved' : 'Save note',
                  icon: AnimatedSwitcher(
                    duration: AppMotion.normal,
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: Tween<double>(begin: 0.6, end: 1).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: AppMotion.pop,
                        ),
                      ),
                      child: child,
                    ),
                    child: Icon(
                      isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      key: ValueKey(isSaved),
                      color: isSaved
                          ? AppColors.highlight
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Miniature stylized document-content graphic representing the visual layout
/// of the note (code/notes sheet, slide deck, exam paper, or structured guide).
class _DocumentContentGraphic extends StatelessWidget {
  const _DocumentContentGraphic({
    required this.note,
    required this.accentColor,
  });

  final NoteModel note;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: Container(
        width: 50,
        height: 58,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accentColor.withValues(alpha: isDark ? 0.22 : 0.14),
              accentColor.withValues(alpha: isDark ? 0.08 : 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(AppSpacing.smallRadius + 4),
          border: Border.all(
            color: accentColor.withValues(alpha: isDark ? 0.35 : 0.28),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: _MiniDocPainter(
            fileType: note.fileType,
            isPastPaper: note.category == NoteCategory.pastPaper,
            accent: accentColor,
            isDark: isDark,
          ),
        ),
      ),
    );
  }
}

class _MiniDocPainter extends CustomPainter {
  const _MiniDocPainter({
    required this.fileType,
    required this.isPastPaper,
    required this.accent,
    required this.isDark,
  });

  final NoteFileType fileType;
  final bool isPastPaper;
  final Color accent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final paperColor = isDark
        ? AppColors.surfaceElevated.withValues(alpha: 0.92)
        : AppColors.white.withValues(alpha: 0.94);
    final lineColor =
        (isDark ? AppColors.textSecondary : AppColors.lightTextSecondary)
            .withValues(alpha: 0.45);
    final accentStrong = accent.withValues(alpha: 0.85);
    final accentSoft = accent.withValues(alpha: 0.28);

    // Miniature sheet inside the tile
    final sheetRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(8, 7, size.width - 16, size.height - 14),
      const Radius.circular(4),
    );
    canvas.drawRRect(sheetRect, Paint()..color = paperColor);
    canvas.drawRRect(
      sheetRect,
      Paint()
        ..color = accentSoft
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Top colored header strip on the miniature sheet
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(8, 7, size.width - 16, 8),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      ),
      Paint()..color = accentStrong,
    );

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    if (isPastPaper) {
      // Exam paper Q&A lines + checkmark seal
      for (var i = 0; i < 3; i++) {
        final y = 21.0 + i * 6.5;
        canvas.drawLine(Offset(13, y), Offset(size.width - 14, y), linePaint);
      }
      canvas.drawCircle(
        Offset(size.width - 15, size.height - 15),
        4.5,
        Paint()..color = accentStrong,
      );
    } else if (fileType == NoteFileType.pptx) {
      // Slide layout with mini bar chart
      canvas.drawLine(
        const Offset(13, 20),
        Offset(size.width - 15, 20),
        linePaint,
      );
      final barPaint = Paint()..color = accentStrong;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(13, 33, 5, 11),
          const Radius.circular(1),
        ),
        barPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(21, 28, 5, 16),
          const Radius.circular(1),
        ),
        barPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(29, 24, 5, 20),
          const Radius.circular(1),
        ),
        barPaint,
      );
    } else if (fileType == NoteFileType.md) {
      // Structured code / markdown block lines
      canvas.drawLine(
        const Offset(13, 21),
        const Offset(26, 21),
        Paint()
          ..color = accentStrong
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(13, 26, size.width - 26, 10),
          const Radius.circular(2),
        ),
        Paint()..color = accentSoft,
      );
      canvas.drawLine(
        const Offset(13, 41),
        Offset(size.width - 16, 41),
        linePaint,
      );
    } else {
      // Classic notes / PDF structured paragraphs + highlight box
      canvas.drawLine(
        const Offset(13, 20),
        Offset(size.width - 14, 20),
        linePaint,
      );
      canvas.drawLine(
        const Offset(13, 25),
        Offset(size.width - 18, 25),
        linePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(13, 30, size.width - 26, 6),
          const Radius.circular(2),
        ),
        Paint()..color = accentSoft,
      );
      canvas.drawLine(
        const Offset(13, 41),
        Offset(size.width - 16, 41),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniDocPainter oldDelegate) =>
      fileType != oldDelegate.fileType ||
      isPastPaper != oldDelegate.isPastPaper ||
      accent != oldDelegate.accent ||
      isDark != oldDelegate.isDark;
}
