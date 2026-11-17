import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:music_player/theme/application_dark_theme.dart';
import 'package:music_player/theme/application_light_theme.dart';

abstract final class ApplicationTheme {
  static ThemeData get light => ApplicationLightTheme.theme;
  static ThemeData get dark => ApplicationDarkTheme.theme;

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
}