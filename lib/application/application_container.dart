import 'package:music_player/application/controller_container.dart';
import 'package:music_player/application/dependency_container.dart';
import 'package:music_player/features/player/data/audio_handler.dart';
import 'package:music_player/core/utils/application_directories.dart';

class ApplicationContainer {
  final DependencyContainer dependencies;
  final ControllerContainer controllers;
  final AudioHandler audioHandler;

  ApplicationContainer._({
    required this.dependencies,
    required this.controllers,
    required this.audioHandler,
  });

  static Future<ApplicationContainer> initialize() async {
    final directories = await ApplicationDirectories.load();
    final dependencies = DependencyContainer.create(directories);
    final controllers = await ControllerContainer.create(dependencies);
    final audioHandler = await AudioHandler.initialize(controllers.playerController, dependencies.metadataRepository);

    return ApplicationContainer._(
      dependencies: dependencies,
      controllers: controllers,
      audioHandler: audioHandler,
    );
  }
}