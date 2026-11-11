import 'package:flutter/material.dart';
import 'package:music_player/theme/tokens/application_colors.dart';

abstract final class ApplicationDarkTheme {
  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ApplicationColors.primary,
        brightness: Brightness.dark,
      ),
    );
  }
}