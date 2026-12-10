import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notenest/data/datasources/local_saved_datasource.dart';
import 'package:notenest/data/datasources/remote_note_datasource.dart';
import 'package:notenest/data/models/note_model.dart';
import 'package:notenest/data/repositories/note_repository.dart';
import 'package:notenest/logic/theme/theme_cubit.dart';
import 'package:notenest/main.dart';
import 'package:notenest/presentation/screens/auth/login_screen.dart';

class _EmptySavedDataSource implements LocalSavedDataSource {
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
  NoteRepository createRepo() => NoteRepository(
    remoteDataSource: MockRemoteNoteDataSource(),
    localSavedDataSource: _EmptySavedDataSource(),
  );

  Future<Brightness> resolveBrightness(
    WidgetTester tester, {
    required ThemeMode option,
    required Brightness platformBrightness,
    bool systemFollowsDevice = false,
  }) async {
    tester.platformDispatcher.platformBrightnessTestValue = platformBrightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(
      NoteNestApp(
        noteRepository: createRepo(),
        systemThemeFollowsDevice: systemFollowsDevice,
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(LoginScreen));
    await context.read<ThemeCubit>().setThemeMode(option);
    await tester.pumpAndSettle();

    return Theme.of(tester.element(find.byType(LoginScreen))).brightness;
  }

  group('Theme behaviour matrix (systemThemeFollowsDevice = false)', () {
    testWidgets('System on light device renders mixed Light look', (
      tester,
    ) async {
      final brightness = await resolveBrightness(
        tester,
        option: ThemeMode.system,
        platformBrightness: Brightness.light,
      );
      expect(brightness, Brightness.light);
    });

    testWidgets('System on dark device still renders mixed Light look', (
      tester,
    ) async {
      final brightness = await resolveBrightness(
        tester,
        option: ThemeMode.system,
        platformBrightness: Brightness.dark,
      );
      expect(brightness, Brightness.light);
    });

    testWidgets('Light on dark device renders mixed Light look', (
      tester,
    ) async {
      final brightness = await resolveBrightness(
        tester,
        option: ThemeMode.light,
        platformBrightness: Brightness.dark,
      );
      expect(brightness, Brightness.light);
    });

    testWidgets('Dark on light device renders fully Dark look', (tester) async {
      final brightness = await resolveBrightness(
        tester,
        option: ThemeMode.dark,
        platformBrightness: Brightness.light,
      );
      expect(brightness, Brightness.dark);
    });
  });

  testWidgets('System follows dark device when systemThemeFollowsDevice=true', (
    tester,
  ) async {
    final brightness = await resolveBrightness(
      tester,
      option: ThemeMode.system,
      platformBrightness: Brightness.dark,
      systemFollowsDevice: true,
    );
    expect(brightness, Brightness.dark);
  });
}
