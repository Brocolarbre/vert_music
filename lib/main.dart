import 'package:flutter/material.dart';
import 'package:music_player/application/application.dart';
import 'package:music_player/application/application_container.dart';
import 'package:music_player/core/theme/theme.dart';
import 'package:music_player/localization/localization.g.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LocaleSettings.useDeviceLocale();

  ApplicationTheme.initialize();
  final container = await ApplicationContainer.initialize();

  runApp(TranslationProvider(child: Application(dependencies: container.dependencies, controllers: container.controllers)));
}