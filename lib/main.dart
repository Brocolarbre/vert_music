import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:music_player/application/application.dart';
import 'package:music_player/application/dependencies.dart';
import 'package:music_player/core/notifications/domain/notification_service.dart';
import 'package:music_player/utils/storage/application_directories.dart';
//import 'package:music_player/utils/test_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dependencies = ApplicationDependencies.create(await ApplicationDirectories.load());
  //await TestUtils.clearApplicationData();
  //await TestUtils.createApplicationData(dependencies);

  await NotificationService.initialize();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    ),
  );

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(Application(dependencies: dependencies));
}