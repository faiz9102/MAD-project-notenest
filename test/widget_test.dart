import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notenest/data/datasources/local_saved_datasource.dart';
import 'package:notenest/data/datasources/remote_note_datasource.dart';
import 'package:notenest/data/models/note_model.dart';
import 'package:notenest/data/repositories/note_repository.dart';
import 'package:notenest/logic/theme/theme_cubit.dart';
import 'package:notenest/main.dart';
import 'package:notenest/presentation/screens/main_shell.dart';
import 'package:notenest/presentation/widgets/note_card.dart';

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

Future<void> _pumpTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  testWidgets(
    'MainShell renders Explore, Directory, and Saved tabs and navigates cleanly',
    (WidgetTester tester) async {
      final repository = NoteRepository(
        remoteDataSource: MockRemoteNoteDataSource(),
        localSavedDataSource: _InMemoryLocalSavedDataSource(),
      );

      await tester.pumpWidget(NoteNestApp(noteRepository: repository));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'login screen layout');
      expect(find.text('Welcome back'), findsOneWidget);
      await tester.ensureVisible(find.text('Continue as guest'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue as guest'));
      await _pumpTransition(tester);
      expect(find.byType(MainShell), findsOneWidget);
      expect(
        Theme.of(tester.element(find.byType(MainShell))).brightness,
        Brightness.light,
      );

      // Verify Explore tab is shown initially with category filter chips
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Directory'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('Start Learning'), findsOneWidget);

      // Filter by Past Papers in Explore
      final pastPapersFilter = find.widgetWithText(ChoiceChip, 'Past Papers');
      await tester.scrollUntilVisible(
        pastPapersFilter,
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(pastPapersFilter);
      await _pumpTransition(tester);
      await tester.tap(pastPapersFilter);
      await _pumpTransition(tester);
      expect(tester.widget<ChoiceChip>(pastPapersFilter).selected, isTrue);

      // Reset filter back to All
      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await _pumpTransition(tester);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'All'))
            .selected,
        isTrue,
      );

      // Navigate to Directory tab
      await tester.tap(find.text('Directory'));
      await _pumpTransition(tester);
      expect(find.text('Academic Directory'), findsOneWidget);
      expect(find.text('Semester 1'), findsWidgets);

      // Navigate to Saved tab
      await tester.tap(find.text('Saved'));
      await _pumpTransition(tester);
      expect(find.text('Saved Notes'), findsOneWidget);
      expect(find.text('No saved notes yet'), findsOneWidget);

      // Tap Browse Directory CTA from empty Saved state
      await tester.tap(find.text('Browse Directory'));
      await _pumpTransition(tester);
      expect(find.text('Academic Directory'), findsOneWidget);

      // Return to Explore and bookmark the first note
      await tester.tap(find.text('Explore'));
      await _pumpTransition(tester);
      await tester.scrollUntilVisible(
        find.text('Recent uploads'),
        240,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -160),
      );
      await _pumpTransition(tester);
      await tester.ensureVisible(find.byType(NoteCard).first);
      await _pumpTransition(tester);
      final bookmark = find.descendant(
        of: find.byType(NoteCard).first,
        matching: find.byIcon(Icons.bookmark_border_rounded),
      );
      await tester.tap(bookmark);
      await _pumpTransition(tester);

      // Switch to Saved tab and verify the bookmarked note appears
      await tester.tap(find.text('Saved'));
      await _pumpTransition(tester);
      expect(find.text('No saved notes yet'), findsNothing);
    },
  );

  testWidgets('Dark theme remains usable at a 360 px phone width', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(() async {
      tester.platformDispatcher.clearPlatformBrightnessTestValue();
      await tester.binding.setSurfaceSize(null);
    });

    final repository = NoteRepository(
      remoteDataSource: MockRemoteNoteDataSource(),
      localSavedDataSource: _InMemoryLocalSavedDataSource(),
    );
    await tester.pumpWidget(NoteNestApp(noteRepository: repository));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: '360px login screen layout');
    await tester.ensureVisible(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as guest'));
    await _pumpTransition(tester);
    expect(find.byType(MainShell), findsOneWidget);
    await tester
        .element(find.byType(MainShell))
        .read<ThemeCubit>()
        .setThemeMode(ThemeMode.dark);
    await tester.pump();

    final layoutException = tester.takeException();
    expect(
      layoutException,
      isNull,
      reason: 'dashboard layout: $layoutException',
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.scrollUntilVisible(
      find.text('Recent uploads'),
      240,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -160),
    );
    await _pumpTransition(tester);
    await tester.ensureVisible(find.byType(NoteCard).first);
    await _pumpTransition(tester);
    final noteCard = find.byType(NoteCard).first;
    await tester.tapAt(tester.getTopLeft(noteCard) + const Offset(20, 20));
    await _pumpTransition(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Back'));
    await _pumpTransition(tester);
    await tester.tap(find.text('Directory'));
    await _pumpTransition(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Saved'));
    await _pumpTransition(tester);
    expect(tester.takeException(), isNull);
  });
}
