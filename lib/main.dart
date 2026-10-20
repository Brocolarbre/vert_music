import 'package:flutter/material.dart';
import 'package:music_player/application/application.dart';
import 'package:music_player/application/dependencies.dart';
import 'package:music_player/utils/test_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TestUtils.createTestFile();
  
  final dependencies = ApplicationDependencies.create();
  runApp(Application(dependencies: dependencies));
}