import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notenest/data/datasources/local_saved_datasource.dart';
import 'package:notenest/data/datasources/remote_note_datasource.dart';
import 'package:notenest/data/models/note_model.dart';
import 'package:notenest/data/repositories/note_repository.dart';
import 'package:notenest/logic/directory/directory_bloc.dart';
import 'package:notenest/logic/directory/directory_event.dart';
import 'package:notenest/logic/directory/directory_state.dart';

class _NoopLocalSavedDataSource implements LocalSavedDataSource {
  @override
  Future<List<NoteModel>> getSavedNotes() async => const [];

  @override
  bool isNoteSaved(String noteId) => false;

  @override
  Future<void> removeSavedNote(String noteId) async {}

  @override
  Future<void> saveNote(NoteModel note) async {}
}

void main() {
  late NoteRepository repository;
  late MockRemoteNoteDataSource remoteDataSource;

  setUp(() {
    remoteDataSource = MockRemoteNoteDataSource();
    repository = NoteRepository(
      remoteDataSource: remoteDataSource,
      localSavedDataSource: _NoopLocalSavedDataSource(),
    );
  });

  group('DirectoryBloc', () {
    blocTest<DirectoryBloc, DirectoryState>(
      'LoadDirectoryHome loads semesters and recentNotes',
      build: () => DirectoryBloc(noteRepository: repository),
      act: (bloc) => bloc.add(const LoadDirectoryHome()),
      wait: const Duration(milliseconds: 300),
      verify: (bloc) {
        expect(bloc.state.isLoading, isFalse);
        expect(bloc.state.semesters, hasLength(8));
        expect(bloc.state.recentNotes, isNotEmpty);
        expect(bloc.state.errorMessage, isNull);
      },
    );

    blocTest<DirectoryBloc, DirectoryState>(
      'drills down Semester -> Course -> Notes and navigates back cleanly',
      build: () => DirectoryBloc(noteRepository: repository),
      act: (bloc) async {
        final semesters = await repository.getSemesters();
        final sem1 = semesters.first;
        bloc.add(SelectSemester(sem1));
        await Future<void>.delayed(const Duration(milliseconds: 150));

        final courses = await repository.getCoursesBySemester(sem1.id);
        bloc.add(SelectCourse(courses.first));
        await Future<void>.delayed(const Duration(milliseconds: 150));

        bloc.add(const FilterByFileType(NoteFileType.pdf));
        await Future<void>.delayed(Duration.zero);

        bloc.add(const NavigateBackInDirectory());
        await Future<void>.delayed(Duration.zero);

        bloc.add(const NavigateBackInDirectory());
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state.selectedSemester, isNull);
        expect(bloc.state.selectedCourse, isNull);
        expect(bloc.state.courses, isEmpty);
        expect(bloc.state.notes, isEmpty);
      },
    );

    blocTest<DirectoryBloc, DirectoryState>(
      'FilterByFileType filters notes for selected course',
      build: () => DirectoryBloc(noteRepository: repository),
      act: (bloc) async {
        final semesters = await repository.getSemesters();
        final courses = await repository.getCoursesBySemester(
          semesters.first.id,
        );
        bloc.add(SelectCourse(courses.first));
        await Future<void>.delayed(const Duration(milliseconds: 150));
        bloc.add(const FilterByFileType(NoteFileType.pdf));
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state.activeFileTypeFilter, NoteFileType.pdf);
        expect(
          bloc.state.filteredNotes.every((n) => n.fileType == NoteFileType.pdf),
          isTrue,
        );
      },
    );

    blocTest<DirectoryBloc, DirectoryState>(
      'SearchNotes finds matching notes and clears when query is empty',
      build: () => DirectoryBloc(noteRepository: repository),
      act: (bloc) async {
        bloc.add(const SearchNotes('CS101'));
        await Future<void>.delayed(const Duration(milliseconds: 150));
        bloc.add(const SearchNotes(''));
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state.searchQuery, isEmpty);
        expect(bloc.state.searchResults, isEmpty);
      },
    );

    blocTest<DirectoryBloc, DirectoryState>(
      'FilterByCategory filters course notes and recent notes by Notes / Past Papers',
      build: () => DirectoryBloc(noteRepository: repository),
      act: (bloc) async {
        bloc.add(const LoadDirectoryHome());
        await Future<void>.delayed(const Duration(milliseconds: 300));
        final courses = await repository.getCoursesBySemester(
          bloc.state.semesters.first.id,
        );
        bloc.add(SelectCourse(courses.first));
        await Future<void>.delayed(const Duration(milliseconds: 150));
        bloc.add(const FilterByCategory(NoteCategory.pastPaper));
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state.activeCategoryFilter, NoteCategory.pastPaper);
        expect(bloc.state.filteredNotes, isNotEmpty);
        expect(
          bloc.state.filteredNotes.every(
            (n) => n.category == NoteCategory.pastPaper,
          ),
          isTrue,
        );
        expect(
          bloc.state.filteredRecentNotes.every(
            (n) => n.category == NoteCategory.pastPaper,
          ),
          isTrue,
        );
      },
    );
  });
}
