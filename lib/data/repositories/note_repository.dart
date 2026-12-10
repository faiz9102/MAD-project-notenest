import 'dart:typed_data';

import '../datasources/local_saved_datasource.dart';
import '../datasources/remote_note_datasource.dart';
import '../datasources/user_notes_datasource.dart';
import '../models/course_model.dart';
import '../models/note_model.dart';
import '../models/semester_model.dart';

/// Coordinates remote academic resources, user-uploaded notes, and local Hive saved notes.
class NoteRepository {
  NoteRepository({
    required RemoteNoteDataSource remoteDataSource,
    required LocalSavedDataSource localSavedDataSource,
    UserNotesDataSource? userNotesDataSource,
  }) : _remote = remoteDataSource,
       _local = localSavedDataSource,
       _userNotes = userNotesDataSource ?? UserNotesDataSource();

  final RemoteNoteDataSource _remote;
  final LocalSavedDataSource _local;
  final UserNotesDataSource _userNotes;

  Future<List<SemesterModel>> getSemesters() => _remote.getSemesters();

  Future<List<CourseModel>> getCoursesBySemester(String semesterId) async {
    final courses = await _remote.getCoursesBySemester(semesterId);
    final userNotes = await _userNotes.getAllUserNotes();
    if (userNotes.isEmpty) return courses;

    return courses.map((course) {
      final extraCount = userNotes
          .where((note) => note.courseId == course.id)
          .length;
      if (extraCount == 0) return course;
      return CourseModel(
        id: course.id,
        semesterId: course.semesterId,
        code: course.code,
        name: course.name,
        department: course.department,
        noteCount: course.noteCount + extraCount,
      );
    }).toList();
  }

  Future<List<NoteModel>> getNotesByCourse(String courseId) async {
    final seedNotes = await _remote.getNotesByCourse(courseId);
    final userNotes = (await _userNotes.getAllUserNotes())
        .where((note) => note.courseId == courseId)
        .toList();
    final merged = [...userNotes, ...seedNotes];
    merged.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    return merged;
  }

  Future<List<NoteModel>> getRecentNotes() async {
    final seedNotes = await _remote.getRecentNotes();
    final userNotes = await _userNotes.getAllUserNotes();
    final merged = [...userNotes, ...seedNotes];
    merged.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    return merged;
  }

  Future<List<NoteModel>> searchNotes(String query) async {
    final seedResults = await _remote.searchNotes(query);
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return seedResults;

    final userNotes = (await _userNotes.getAllUserNotes()).where((note) {
      return note.title.toLowerCase().contains(trimmed) ||
          note.description.toLowerCase().contains(trimmed) ||
          note.subjectName.toLowerCase().contains(trimmed) ||
          note.department.toLowerCase().contains(trimmed) ||
          note.courseCode.toLowerCase().contains(trimmed) ||
          note.authorName.toLowerCase().contains(trimmed) ||
          note.fileName.toLowerCase().contains(trimmed);
    }).toList();

    final merged = [...userNotes, ...seedResults];
    merged.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    return merged;
  }

  Future<List<NoteModel>> getUserUploads(String uploaderId) =>
      _userNotes.getUserNotesByUploader(uploaderId);

  Future<void> uploadNote(NoteModel note, Uint8List bytes) =>
      _userNotes.saveUserNote(note, bytes);

  Future<void> updateUserNote(NoteModel note) =>
      _userNotes.updateUserNote(note);

  Future<void> deleteUserNote(String noteId) async {
    await _userNotes.deleteUserNote(noteId);
    if (_local.isNoteSaved(noteId)) {
      await _local.removeSavedNote(noteId);
    }
  }

  Future<Uint8List?> getUploadedFileBytes(String noteId) =>
      _userNotes.getFileBytes(noteId);

  Future<NoteModel?> getNoteById(String noteId) async {
    final recent = await getRecentNotes();
    for (final note in recent) {
      if (note.id == noteId) return note;
    }
    return null;
  }

  Future<List<NoteModel>> getSavedNotes() => _local.getSavedNotes();

  Future<void> saveNote(NoteModel note) => _local.saveNote(note);

  Future<void> removeSavedNote(String noteId) => _local.removeSavedNote(noteId);

  bool isNoteSaved(String noteId) => _local.isNoteSaved(noteId);
}
