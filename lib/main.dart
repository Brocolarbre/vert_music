import 'package:flutter/material.dart';
import 'package:music_player/application/application.dart';
import 'package:music_player/application/dependencies.dart';
import 'package:music_player/utils/storage/application_directories.dart';
import 'package:music_player/utils/test_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await TestUtils.createTestData();

  final documentsDirectory = await ApplicationDirectories.getPath(ApplicationDirectory.documents);
  final supportDirectory = await ApplicationDirectories.getPath(ApplicationDirectory.support);

  final dependencies = ApplicationDependencies.create(documentsDirectory, supportDirectory);
  runApp(Application(dependencies: dependencies));
}