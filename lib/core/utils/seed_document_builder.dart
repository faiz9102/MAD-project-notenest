import 'dart:convert';
import 'dart:typed_data';

import '../../data/models/note_model.dart';

/// Builds downloadable file bytes for seeded notes that do not have user-uploaded
/// binary bytes stored in Hive. Produces a valid minimal PDF for `.pdf` notes
/// and readable UTF-8 document bytes for other formats.
Uint8List buildSeedNoteBytes(NoteModel note) {
  final lines = <String>[
    note.title,
    '',
    if (note.department.isNotEmpty) 'Department: ${note.department}',
    if (note.subjectName.isNotEmpty) 'Subject: ${note.subjectName}',
    'Author: ${note.authorName}',
    'File: ${note.fileName}',
    '',
    'Description:',
    note.description.isNotEmpty
        ? note.description
        : 'Study material shared via NoteNest (NUML).',
    if (note.previewContent.isNotEmpty) ...[
      '',
      'Study Notes:',
      ...note.previewContent.split('\n'),
    ],
  ];

  if (note.fileType == NoteFileType.pdf) {
    return _buildSimplePdf(lines);
  }
  return Uint8List.fromList(utf8.encode(lines.join('\n')));
}

Uint8List _buildSimplePdf(List<String> rawLines) {
  // Wrap long lines cleanly at ~78 chars and escape PDF string delimiters.
  final wrapped = <String>[];
  for (final raw in rawLines) {
    final safe = raw
        .replaceAll(RegExp(r'[^\x20-\x7E]'), ' ')
        .replaceAll(r'\', r'\\')
        .replaceAll('(', r'\(')
        .replaceAll(')', r'\)');
    if (safe.length <= 78) {
      wrapped.add(safe);
    } else {
      var start = 0;
      while (start < safe.length) {
        final end = (start + 78).clamp(0, safe.length);
        wrapped.add(safe.substring(start, end));
        start = end;
      }
    }
  }

  final streamBuf = StringBuffer()
    ..writeln('BT')
    ..writeln('/F1 12 Tf')
    ..writeln('50 760 Td')
    ..writeln('16 TL');
  for (var i = 0; i < wrapped.length && i < 42; i++) {
    if (i == 0) {
      streamBuf.writeln('(${wrapped[i]}) Tj');
    } else {
      streamBuf.writeln('T* (${wrapped[i]}) Tj');
    }
  }
  streamBuf.writeln('ET');

  final streamStr = streamBuf.toString();
  final streamBytes = latin1.encode(streamStr);

  final objects = <String>[
    '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n',
    '2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n',
    '3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>\nendobj\n',
    '4 0 obj\n<< /Length ${streamBytes.length} >>\nstream\n$streamStr\nendstream\nendobj\n',
    '5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
  ];

  final out = StringBuffer()..write('%PDF-1.4\n');
  final offsets = <int>[0];
  for (final obj in objects) {
    offsets.add(out.length);
    out.write(obj);
  }
  final xrefPos = out.length;
  out.writeln('xref');
  out.writeln('0 ${objects.length + 1}');
  out.writeln('0000000000 65535 f ');
  for (var i = 1; i < offsets.length; i++) {
    out.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
  }
  out.writeln('trailer');
  out.writeln('<< /Size ${objects.length + 1} /Root 1 0 R >>');
  out.writeln('startxref');
  out.writeln('$xrefPos');
  out.writeln('%%EOF');

  return Uint8List.fromList(latin1.encode(out.toString()));
}
