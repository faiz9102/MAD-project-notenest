import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({this.settingsBox}) : super(ThemeMode.system);

  static const String _themeModeKey = 'theme_mode';
  final Box<dynamic>? settingsBox;
  ThemeMode? _memoryMode;

  Future<void> load() async {
    final stored = settingsBox?.get(_themeModeKey) ?? _memoryMode?.name;
    emit(_parse(stored));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final box = settingsBox;
    if (box != null) {
      await box.put(_themeModeKey, mode.name);
      await box.flush();
    } else {
      _memoryMode = mode;
    }
    emit(mode);
  }

  ThemeMode _parse(Object? value) => switch (value) {
    'dark' => ThemeMode.dark,
    'light' => ThemeMode.light,
    'system' => ThemeMode.system,
    _ => ThemeMode.system,
  };
}
