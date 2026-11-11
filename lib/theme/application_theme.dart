import 'package:flutter/material.dart';
import 'package:music_player/theme/application_dark_theme.dart';
import 'package:music_player/theme/application_light_theme.dart';

abstract final class ApplicationTheme {
  static ThemeData get light => ApplicationLightTheme.theme;
  static ThemeData get dark => ApplicationDarkTheme.theme;
}