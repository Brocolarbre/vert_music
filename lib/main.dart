import 'package:flutter/material.dart';
import 'package:vert_music/application/application.dart';
import 'package:vert_music/application/application_container.dart';
import 'package:vert_music/core/platform/database/database_platform_initializer.dart';
import 'package:vert_music/core/theme/theme.dart';
import 'package:vert_music/localization/localization.g.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DatabasePlatformInitializer.initialize();

  ApplicationTheme.initialize();
  final container = await ApplicationContainer.initialize();

  runApp(TranslationProvider(child: Application(dependencies: container.dependencies, controllers: container.controllers)));
}