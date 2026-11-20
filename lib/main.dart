import 'package:flutter/material.dart';
import 'package:music_player/application/application.dart';
import 'package:music_player/application/application_container.dart';
import 'package:music_player/core/theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ApplicationTheme.initialize();
  final container = await ApplicationContainer.initialize();

  runApp(Application(dependencies: container.dependencies, controllers: container.controllers));
}