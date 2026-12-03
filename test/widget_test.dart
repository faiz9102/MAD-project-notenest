import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notenest/data/datasources/local_saved_datasource.dart';
import 'package:notenest/data/datasources/remote_note_datasource.dart';
import 'package:notenest/data/models/note_model.dart';
import 'package:notenest/data/repositories/note_repository.dart';
import 'package:notenest/main.dart';

class _InMemoryLocalSavedDataSource implements LocalSavedDataSource {
  final Map<String, NoteModel> _store = {};

  @override
  Future<List<NoteModel>> getSavedNotes() async => _store.values.toList();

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
  testWidgets('MainShell renders Explore, Directory, and Saved tabs and navigates cleanly',
      (WidgetTester tester) async {
    final repository = NoteRepository(
      remoteDataSource: MockRemoteNoteDataSource(),
      localSavedDataSource: _InMemoryLocalSavedDataSource(),
    );

    await tester.pumpWidget(NoteNestApp(noteRepository: repository));
    await tester.pumpAndSettle();

    // Verify Explore tab is shown initially with category filter chips
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Directory'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Discover Academic Notes'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Past Papers'), findsOneWidget);

    // Filter by Past Papers in Explore
    await tester.tap(find.text('Past Papers'));
    await tester.pumpAndSettle();
    expect(find.text('Past Paper'), findsWidgets);

    // Reset filter back to All
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    // Navigate to Directory tab
    await tester.tap(find.text('Directory'));
    await tester.pumpAndSettle();
    expect(find.text('Academic Directory'), findsOneWidget);
    expect(find.text('Semester 1'), findsWidgets);

    // Navigate to Saved tab
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Notes'), findsOneWidget);
    expect(find.text('No saved notes yet'), findsOneWidget);

    // Tap Browse Directory CTA from empty Saved state
    await tester.tap(find.text('Browse Directory'));
    await tester.pumpAndSettle();
    expect(find.text('Academic Directory'), findsOneWidget);

    // Return to Explore and bookmark the first note
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.bookmark_border_rounded).first);
    await tester.pumpAndSettle();

    // Switch to Saved tab and verify the bookmarked note appears
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('No saved notes yet'), findsNothing);
  });
}
