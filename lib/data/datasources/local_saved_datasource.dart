import 'package:hive/hive.dart';

import '../models/note_model.dart';

/// Local persistence for saved/bookmarked notes using Hive.
class LocalSavedDataSource {
  LocalSavedDataSource(this._box);

  final Box<dynamic> _box;

  Future<List<NoteModel>> getSavedNotes() async {
    final notes = <NoteModel>[];
    for (final raw in _box.values) {
      if (raw is Map) {
        final jsonMap = Map<String, dynamic>.from(raw);
        notes.add(NoteModel.fromJson(jsonMap));
      }
    }
    notes.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    return notes;
  }

  Future<void> saveNote(NoteModel note) async {
    await _box.put(note.id, note.toJson());
  }

  Future<void> removeSavedNote(String noteId) async {
    await _box.delete(noteId);
  }

  bool isNoteSaved(String noteId) {
    return _box.containsKey(noteId);
  }
}
