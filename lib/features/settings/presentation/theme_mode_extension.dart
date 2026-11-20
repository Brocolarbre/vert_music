import 'package:flutter/material.dart';
import 'package:music_player/features/settings/domain/theme_mode.dart';

extension ThemeModeMapper on ApplicationThemeMode {
  ThemeMode toThemeMode() {
    switch (this) {
      case ApplicationThemeMode.dark: return ThemeMode.dark;
      case ApplicationThemeMode.light: return ThemeMode.light;
      case ApplicationThemeMode.system: return ThemeMode.system;
    }
  }
}