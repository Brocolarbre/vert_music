import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:music_player/core/theme/colors.dart';

abstract final class ApplicationTheme {
  static ThemeData light = _buildTheme(Brightness.light);
  static ThemeData dark = _buildTheme(Brightness.dark);

  static void initialize() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
    );

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  static ThemeData _buildTheme(Brightness brightness) {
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
      brightness: brightness,
      useMaterial3: true,
      colorScheme: colorScheme,
      inputDecorationTheme: inputDecorationTheme,
    );
  }
}