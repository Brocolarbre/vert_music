import 'package:flutter/material.dart';
import 'package:music_player/application/application.dart';
import 'package:music_player/application/dependencies.dart';
import 'package:music_player/theme/application_theme.dart';
import 'package:music_player/utils/test_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ApplicationTheme.initialize();

  final dependencies = await ApplicationDependencies.initialize();

  await TestUtils.clearApplicationData();
  await TestUtils.createApplicationData(dependencies.services);

  runApp(Application(services: dependencies.services, controllers: dependencies.controllers));
}