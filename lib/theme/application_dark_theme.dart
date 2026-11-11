import 'package:flutter/material.dart';
import 'package:music_player/theme/tokens/application_colors.dart';

abstract final class ApplicationDarkTheme {
  static ThemeData get theme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: ApplicationColors.primary,
      brightness: Brightness.dark,
    );

    final inputDecorationTheme = InputDecorationTheme(
      hintStyle: TextStyle(
        color: colorScheme.onSurface.withValues(alpha: ApplicationColors.opacityMedium),
      ),
    );

    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      colorScheme: colorScheme,
      inputDecorationTheme: inputDecorationTheme,
    );
  }
}