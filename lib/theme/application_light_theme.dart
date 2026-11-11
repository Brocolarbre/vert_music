import 'package:flutter/material.dart';
import 'package:music_player/theme/tokens/application_colors.dart';

abstract final class ApplicationLightTheme {
  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ApplicationColors.primary,
        brightness: Brightness.light,
      ),
    );
  }
}