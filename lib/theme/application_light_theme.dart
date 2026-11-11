import 'package:flutter/material.dart';
import 'package:music_player/theme/tokens/application_colors.dart';

abstract final class ApplicationLightTheme {
  static ThemeData get theme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: ApplicationColors.primary,
      brightness: Brightness.light,
    );

    final inputDecorationTheme = InputDecorationTheme(
      hintStyle: TextStyle(
        color: colorScheme.onSurface.withValues(alpha: ApplicationColors.opacityMedium),
      ),
    );

    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      colorScheme: colorScheme,
      inputDecorationTheme: inputDecorationTheme,
    );
  }
}