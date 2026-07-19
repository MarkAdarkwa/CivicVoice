import 'package:flutter/material.dart';

/// Holds the app's current theme mode (system/light/dark).
/// Wrap MaterialApp in a ValueListenableBuilder listening to this
/// to react to changes, and call setThemeMode/toggle to switch.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.system);

  void setThemeMode(ThemeMode mode) => value = mode;

  void cycle() {
    value = switch (value) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
  }
}

final themeController = ThemeController();
