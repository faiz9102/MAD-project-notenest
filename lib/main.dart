import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local_saved_datasource.dart';
import 'data/datasources/remote_note_datasource.dart';
import 'data/repositories/note_repository.dart';
import 'logic/directory/directory_bloc.dart';
import 'logic/directory/directory_event.dart';
import 'logic/saved/saved_bloc.dart';
import 'logic/saved/saved_event.dart';
import 'presentation/screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final savedBox = await Hive.openBox<dynamic>(AppConstants.savedNotesBox);

  final repository = NoteRepository(
    remoteDataSource: MockRemoteNoteDataSource(),
    localSavedDataSource: LocalSavedDataSource(savedBox),
  );

  runApp(NoteNestApp(noteRepository: repository));
}

/// Root widget for NoteNest.
class NoteNestApp extends StatelessWidget {
  const NoteNestApp({
    super.key,
    required this.noteRepository,
  });

  final NoteRepository noteRepository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<NoteRepository>.value(
      value: noteRepository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<DirectoryBloc>(
            create: (context) => DirectoryBloc(
              noteRepository: context.read<NoteRepository>(),
            )..add(const LoadDirectoryHome()),
          ),
          BlocProvider<SavedBloc>(
            create: (context) => SavedBloc(
              noteRepository: context.read<NoteRepository>(),
            )..add(const LoadSavedNotes()),
          ),
        ],
        child: MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: const MainShell(),
        ),
      ),
    );
  }
}
