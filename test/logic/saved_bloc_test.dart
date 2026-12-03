import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notenest/data/datasources/local_saved_datasource.dart';
import 'package:notenest/data/datasources/remote_note_datasource.dart';
import 'package:notenest/data/models/note_model.dart';
import 'package:notenest/data/repositories/note_repository.dart';
import 'package:notenest/logic/saved/saved_bloc.dart';
import 'package:notenest/logic/saved/saved_event.dart';
import 'package:notenest/logic/saved/saved_state.dart';

class _InMemoryLocalSavedDataSource implements LocalSavedDataSource {
  final Map<String, NoteModel> _store = {};

  @override
  Future<List<NoteModel>> getSavedNotes() async {
    final notes = _store.values.toList()
      ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    return notes;
  }

  @override
  bool isNoteSaved(String noteId) => _store.containsKey(noteId);

  @override
  Future<void> removeSavedNote(String noteId) async {
    _store.remove(noteId);
  }

  @override
  Future<void> saveNote(NoteModel note) async {
    _store[note.id] = note;
  }
}

void main() {
  late NoteRepository repository;
  late _InMemoryLocalSavedDataSource localDataSource;

  final sampleNote = NoteModel(
    id: 'n_test_1',
    courseId: 'c_cs101',
    semesterId: 'sem_1',
    courseCode: 'CS101',
    title: 'Binary & Logic Gates',
    description: 'Introductory digital logic notes.',
    fileName: 'cs101_logic.pdf',
    fileType: NoteFileType.pdf,
    fileSizeLabel: '1.2 MB',
    authorName: 'Dr. Ada',
    uploadedAt: DateTime(2026, 3, 1),
    previewContent: 'AND, OR, NOT gates overview.',
  );

  setUp(() {
    localDataSource = _InMemoryLocalSavedDataSource();
    repository = NoteRepository(
      remoteDataSource: MockRemoteNoteDataSource(),
      localSavedDataSource: localDataSource,
    );
  });

  group('SavedBloc', () {
    blocTest<SavedBloc, SavedState>(
      'emits [SavedLoading, SavedLoaded] when LoadSavedNotes is added',
      build: () => SavedBloc(noteRepository: repository),
      act: (bloc) => bloc.add(const LoadSavedNotes()),
      expect: () => [
        const SavedLoading(),
        const SavedLoaded(notes: [], savedIds: {}),
      ],
    );

    blocTest<SavedBloc, SavedState>(
      'saves and then removes a note when ToggleSaveNote is added twice',
      build: () => SavedBloc(noteRepository: repository),
      act: (bloc) async {
        bloc.add(ToggleSaveNote(sampleNote));
        await Future<void>.delayed(Duration.zero);
        bloc.add(ToggleSaveNote(sampleNote));
      },
      expect: () => [
        SavedLoaded(notes: [sampleNote], savedIds: {sampleNote.id}),
        const SavedLoaded(notes: [], savedIds: {}),
      ],
    );

    blocTest<SavedBloc, SavedState>(
      'removes a saved note when RemoveSavedNote is added',
      build: () => SavedBloc(noteRepository: repository),
      seed: () => SavedLoaded(notes: [sampleNote], savedIds: {sampleNote.id}),
      setUp: () async => localDataSource.saveNote(sampleNote),
      act: (bloc) => bloc.add(RemoveSavedNote(sampleNote.id)),
      expect: () => [
        const SavedLoaded(notes: [], savedIds: {}),
      ],
    );
  });
}
