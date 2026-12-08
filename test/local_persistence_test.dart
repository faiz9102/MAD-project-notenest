import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:notenest/data/repositories/auth_repository.dart';
import 'package:notenest/logic/theme/theme_cubit.dart';

void main() {
  test('Hive restores accounts, sessions, and theme preference', () async {
    final directory = await Directory.systemTemp.createTemp('notenest-test-');
    try {
      Hive.init(directory.path);
      final usersBox = await Hive.openBox<dynamic>('users');
      final sessionBox = await Hive.openBox<dynamic>('session');
      final settingsBox = await Hive.openBox<dynamic>('settings');
      final repository = LocalAuthRepository(
        usersBox: usersBox,
        sessionBox: sessionBox,
      );

      final registered = await repository.register(
        fullName: 'Amina Khan',
        email: 'amina@numl.edu.pk',
        rollNumber: 'NUML-123',
        department: 'Computer Science',
        semester: 3,
        campus: 'Islamabad',
        password: 'study1234',
      );

      final restoredRepository = LocalAuthRepository(
        usersBox: usersBox,
        sessionBox: sessionBox,
      );
      expect((await restoredRepository.currentUser())?.id, registered.id);

      final theme = ThemeCubit(settingsBox: settingsBox);
      await theme.setThemeMode(ThemeMode.dark);
      final restoredTheme = ThemeCubit(settingsBox: settingsBox);
      await restoredTheme.load();
      expect(restoredTheme.state, ThemeMode.dark);
      await theme.close();
      await restoredTheme.close();
    } finally {
      await Hive.close();
      await directory.delete(recursive: true);
    }
  });
}
