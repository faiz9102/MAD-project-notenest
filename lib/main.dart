import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local_saved_datasource.dart';
import 'data/datasources/remote_note_datasource.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/note_repository.dart';
import 'logic/auth/auth_cubit.dart';
import 'logic/directory/directory_bloc.dart';
import 'logic/directory/directory_event.dart';
import 'logic/saved/saved_bloc.dart';
import 'logic/saved/saved_event.dart';
import 'logic/theme/theme_cubit.dart';
import 'presentation/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final savedBox = await Hive.openBox<dynamic>(AppConstants.savedNotesBox);
  final usersBox = await Hive.openBox<dynamic>(AppConstants.usersBox);
  final sessionBox = await Hive.openBox<dynamic>(AppConstants.sessionBox);
  final settingsBox = await Hive.openBox<dynamic>(AppConstants.settingsBox);

  final repository = NoteRepository(
    remoteDataSource: MockRemoteNoteDataSource(),
    localSavedDataSource: LocalSavedDataSource(savedBox),
  );
  final authRepository = LocalAuthRepository(
    usersBox: usersBox,
    sessionBox: sessionBox,
  );

  runApp(
    NoteNestApp(
      noteRepository: repository,
      authRepository: authRepository,
      settingsBox: settingsBox,
    ),
  );
}

/// Root widget for NoteNest.
class NoteNestApp extends StatelessWidget {
  NoteNestApp({
    super.key,
    required this.noteRepository,
    AuthRepository? authRepository,
    this.settingsBox,
  }) : authRepository = authRepository ?? LocalAuthRepository();

  final NoteRepository noteRepository;
  final AuthRepository authRepository;
  final Box<dynamic>? settingsBox;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<NoteRepository>.value(
      value: noteRepository,
      child: RepositoryProvider<AuthRepository>.value(
        value: authRepository,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<DirectoryBloc>(
              create: (context) =>
                  DirectoryBloc(noteRepository: context.read<NoteRepository>())
                    ..add(const LoadDirectoryHome()),
            ),
            BlocProvider<SavedBloc>(
              create: (context) =>
                  SavedBloc(noteRepository: context.read<NoteRepository>())
                    ..add(const LoadSavedNotes()),
            ),
            BlocProvider<AuthCubit>(
              create: (context) =>
                  AuthCubit(context.read<AuthRepository>())..initialize(),
            ),
            BlocProvider<ThemeCubit>(
              create: (_) => ThemeCubit(settingsBox: settingsBox)..load(),
            ),
          ],
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) => MaterialApp(
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              home: const SplashScreen(),
            ),
          ),
        ),
      ),
    );
  }
}
