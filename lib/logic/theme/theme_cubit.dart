import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({this.settingsBox}) : super(ThemeMode.light);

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
    } else {
      _memoryMode = mode;
    }
    emit(mode);
  }

  ThemeMode _parse(Object? value) => switch (value) {
    'dark' => ThemeMode.dark,
    'system' => ThemeMode.system,
    'light' => ThemeMode.light,
    _ => ThemeMode.light,
  };
}
