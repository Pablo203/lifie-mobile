import 'package:flutter/material.dart';

class ThemeModeNotifier extends ValueNotifier<ThemeMode> {
  final Brightness systemBrightness =
      WidgetsBinding.instance.platformDispatcher.platformBrightness;

  ThemeModeNotifier() : super(ThemeMode.system);

  void toggleTheme() {
    if (value == ThemeMode.system) {
      if (systemBrightness == Brightness.dark) {
        value = ThemeMode.light;
      } else {
        value = ThemeMode.dark;
      }
    } else if (value == ThemeMode.light) {
      value = ThemeMode.dark;
    } else if (value == ThemeMode.dark) {
      value = ThemeMode.light;
    } else {
      value = ThemeMode.system;
    }
  }

  void setTheme(ThemeMode mode) {
    value = mode;
  }
}

final themeModeNotifier = ThemeModeNotifier();
