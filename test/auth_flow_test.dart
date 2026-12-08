import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notenest/data/datasources/local_saved_datasource.dart';
import 'package:notenest/data/datasources/remote_note_datasource.dart';
import 'package:notenest/data/models/note_model.dart';
import 'package:notenest/data/repositories/auth_repository.dart';
import 'package:notenest/data/repositories/note_repository.dart';
import 'package:notenest/main.dart';
import 'package:notenest/presentation/screens/main_shell.dart';

class _MemorySavedNotes implements LocalSavedDataSource {
  @override
  Future<List<NoteModel>> getSavedNotes() async => [];

  @override
  bool isNoteSaved(String noteId) => false;

  @override
  Future<void> removeSavedNote(String noteId) async {}

  @override
  Future<void> saveNote(NoteModel note) async {}
}

void main() {
  testWidgets('sign in verifies an existing account and opens the dashboard', (
    tester,
  ) async {
    final authRepository = LocalAuthRepository();
    await authRepository.register(
      fullName: 'Amina Khan',
      email: 'amina@numl.edu.pk',
      rollNumber: 'NUML-123',
      department: 'Computer Science',
      semester: 3,
      campus: 'Islamabad',
      password: 'study1234',
    );
    await authRepository.logout();

    final repository = NoteRepository(
      remoteDataSource: MockRemoteNoteDataSource(),
      localSavedDataSource: _MemorySavedNotes(),
    );
    await tester.pumpWidget(
      NoteNestApp(noteRepository: repository, authRepository: authRepository),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'amina@numl.edu.pk',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'study1234');
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.byType(MainShell), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registration creates an account and opens the dashboard', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = NoteRepository(
      remoteDataSource: MockRemoteNoteDataSource(),
      localSavedDataSource: _MemorySavedNotes(),
    );
    await tester.pumpWidget(NoteNestApp(noteRepository: repository));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Amina Khan');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'amina@numl.edu.pk',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'NUML-123');

    final departmentField = find.byType(DropdownButtonFormField<String>).first;
    await tester.ensureVisible(departmentField);
    await tester.tap(departmentField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Computer Science').last);
    await tester.pumpAndSettle();

    final semesterField = find.byType(DropdownButtonFormField<int>);
    await tester.ensureVisible(semesterField);
    await tester.tap(semesterField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semester 3').last);
    await tester.pumpAndSettle();

    final campusField = find.byType(DropdownButtonFormField<String>).last;
    await tester.ensureVisible(campusField);
    await tester.tap(campusField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Islamabad').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(3), 'study1234');
    await tester.enterText(find.byType(TextFormField).at(4), 'study1234');
    await tester.ensureVisible(find.text('Create account').last);
    await tester.tap(find.text('Create account').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.byType(MainShell), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
