import '../datasources/local_saved_datasource.dart';
import '../datasources/remote_note_datasource.dart';
import '../models/course_model.dart';
import '../models/note_model.dart';
import '../models/semester_model.dart';

/// Coordinates remote academic resources and local Hive saved notes.
class NoteRepository {
  NoteRepository({
    required RemoteNoteDataSource remoteDataSource,
    required LocalSavedDataSource localSavedDataSource,
  })  : _remote = remoteDataSource,
        _local = localSavedDataSource;

  final RemoteNoteDataSource _remote;
  final LocalSavedDataSource _local;

  Future<List<SemesterModel>> getSemesters() => _remote.getSemesters();

  Future<List<CourseModel>> getCoursesBySemester(String semesterId) =>
      _remote.getCoursesBySemester(semesterId);

  Future<List<NoteModel>> getNotesByCourse(String courseId) =>
      _remote.getNotesByCourse(courseId);

  Future<List<NoteModel>> getRecentNotes() => _remote.getRecentNotes();

  Future<List<NoteModel>> searchNotes(String query) =>
      _remote.searchNotes(query);

  Future<List<NoteModel>> getSavedNotes() => _local.getSavedNotes();

  Future<void> saveNote(NoteModel note) => _local.saveNote(note);

  Future<void> removeSavedNote(String noteId) => _local.removeSavedNote(noteId);

  bool isNoteSaved(String noteId) => _local.isNoteSaved(noteId);
}
