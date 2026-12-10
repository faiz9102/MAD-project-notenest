import 'dart:typed_data';

import 'package:hive/hive.dart';

import '../models/note_model.dart';

/// Local Hive persistence for user-uploaded notes and their raw file bytes.
class UserNotesDataSource {
  UserNotesDataSource({this.notesBox, this.filesBox});

  final Box<dynamic>? notesBox;
  final Box<dynamic>? filesBox;

  final Map<String, Map<String, dynamic>> _memoryNotes = {};
  final Map<String, Uint8List> _memoryFiles = {};

  Future<List<NoteModel>> getAllUserNotes() async {
    final notes = <NoteModel>[];
    final box = notesBox;
    if (box != null) {
      for (final raw in box.values) {
        if (raw is Map) {
          notes.add(NoteModel.fromJson(Map<String, dynamic>.from(raw)));
        }
      }
    } else {
      for (final raw in _memoryNotes.values) {
        notes.add(NoteModel.fromJson(Map<String, dynamic>.from(raw)));
      }
    }
    notes.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    return notes;
  }

  Future<List<NoteModel>> getUserNotesByUploader(String uploaderId) async {
    final all = await getAllUserNotes();
    return all
        .where(
          (note) =>
              note.uploaderId?.toLowerCase() == uploaderId.trim().toLowerCase(),
        )
        .toList();
  }

  Future<void> saveUserNote(NoteModel note, Uint8List bytes) async {
    final json = note.toJson();
    final nBox = notesBox;
    final fBox = filesBox;
    if (nBox != null) {
      await nBox.put(note.id, json);
      await nBox.flush();
    } else {
      _memoryNotes[note.id] = json;
    }
    if (fBox != null) {
      await fBox.put(note.id, bytes);
      await fBox.flush();
    } else {
      _memoryFiles[note.id] = bytes;
    }
  }

  Future<void> updateUserNote(NoteModel note) async {
    final json = note.toJson();
    final nBox = notesBox;
    if (nBox != null) {
      await nBox.put(note.id, json);
      await nBox.flush();
    } else {
      _memoryNotes[note.id] = json;
    }
  }

  Future<void> deleteUserNote(String noteId) async {
    final nBox = notesBox;
    final fBox = filesBox;
    if (nBox != null) {
      await nBox.delete(noteId);
      await nBox.flush();
    } else {
      _memoryNotes.remove(noteId);
    }
    if (fBox != null) {
      await fBox.delete(noteId);
      await fBox.flush();
    } else {
      _memoryFiles.remove(noteId);
    }
  }

  Future<Uint8List?> getFileBytes(String noteId) async {
    final fBox = filesBox;
    if (fBox != null) {
      final raw = fBox.get(noteId);
      if (raw is Uint8List) return raw;
      if (raw is List) return Uint8List.fromList(raw.cast<int>());
      return null;
    }
    return _memoryFiles[noteId];
  }
}
