import 'package:flutter/material.dart';
import 'package:music_player/application/application.dart';
import 'package:music_player/application/dependencies.dart';
import 'package:music_player/utils/storage/application_directories.dart';
import 'package:music_player/utils/test_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final directories = await ApplicationDirectories.load();
  await TestUtils.createApplicationData(directories);

  final dependencies = ApplicationDependencies.create(directories);
  runApp(Application(dependencies: dependencies));
}