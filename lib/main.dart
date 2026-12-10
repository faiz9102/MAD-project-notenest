import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_motion.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local_saved_datasource.dart';
import 'data/datasources/remote_note_datasource.dart';
import 'data/datasources/user_notes_datasource.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/note_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'logic/auth/auth_cubit.dart';
import 'logic/auth/auth_state.dart';
import 'logic/directory/directory_bloc.dart';
import 'logic/directory/directory_event.dart';
import 'logic/notifications/notifications_cubit.dart';
import 'logic/saved/saved_bloc.dart';
import 'logic/saved/saved_event.dart';
import 'logic/theme/theme_cubit.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/widgets/common/app_snackbar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final savedBox = await Hive.openBox<dynamic>(AppConstants.savedNotesBox);
  final usersBox = await Hive.openBox<dynamic>(AppConstants.usersBox);
  final sessionBox = await Hive.openBox<dynamic>(AppConstants.sessionBox);
  final settingsBox = await Hive.openBox<dynamic>(AppConstants.settingsBox);
  final notificationsBox = await Hive.openBox<dynamic>(
    AppConstants.notificationsBox,
  );
  final userNotesBox = await Hive.openBox<dynamic>(AppConstants.userNotesBox);
  final filesBox = await Hive.openBox<dynamic>(AppConstants.filesBox);

  final repository = NoteRepository(
    remoteDataSource: MockRemoteNoteDataSource(),
    localSavedDataSource: LocalSavedDataSource(savedBox),
    userNotesDataSource: UserNotesDataSource(
      notesBox: userNotesBox,
      filesBox: filesBox,
    ),
  );
  final authRepository = LocalAuthRepository(
    usersBox: usersBox,
    sessionBox: sessionBox,
  );
  final notificationRepository = NotificationRepository(
    notificationsBox: notificationsBox,
  );

  runApp(
    NoteNestApp(
      noteRepository: repository,
      authRepository: authRepository,
      notificationRepository: notificationRepository,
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
    NotificationRepository? notificationRepository,
    this.settingsBox,
    this.systemThemeFollowsDevice = AppConstants.systemThemeFollowsDevice,
  }) : authRepository = authRepository ?? LocalAuthRepository(),
       notificationRepository =
           notificationRepository ?? NotificationRepository();

  final NoteRepository noteRepository;
  final AuthRepository authRepository;
  final NotificationRepository notificationRepository;
  final Box<dynamic>? settingsBox;
  final bool systemThemeFollowsDevice;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<NoteRepository>.value(value: noteRepository),
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<NotificationRepository>.value(
          value: notificationRepository,
        ),
      ],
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
          BlocProvider<NotificationsCubit>(
            create: (context) =>
                NotificationsCubit(context.read<NotificationRepository>()),
          ),
        ],
        child: BlocListener<AuthCubit, AuthState>(
          listener: (context, authState) {
            final notificationsCubit = context.read<NotificationsCubit>();
            if (authState is Authenticated) {
              notificationsCubit.ensureFirstLoginTips(authState.user.id);
            } else if (authState is Unauthenticated || authState is Guest) {
              notificationsCubit.clearForGuest();
            }
          },
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              final effectiveThemeMode =
                  themeMode == ThemeMode.system && !systemThemeFollowsDevice
                  ? ThemeMode.light
                  : themeMode;
              return MaterialApp(
                title: AppConstants.appName,
                debugShowCheckedModeBanner: false,
                scaffoldMessengerKey: AppSnackBar.messengerKey,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: effectiveThemeMode,
                themeAnimationDuration: AppMotion.normal,
                themeAnimationCurve: AppMotion.easeOutCubic,
                home: const SplashScreen(),
              );
            },
          ),
        ),
      ),
    );
  }
}
