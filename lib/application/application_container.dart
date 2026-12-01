import 'package:vert_music/application/controller_container.dart';
import 'package:vert_music/application/dependency_container.dart';
import 'package:vert_music/features/player/data/audio_handler.dart';
import 'package:vert_music/core/utils/application_directories.dart';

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
    final dependencies = await DependencyContainer.create(directories);
    final controllers = await ControllerContainer.create(dependencies);
    final audioHandler = await AudioHandler.initialize(controllers.playerController, dependencies.metadataRepository);

    return ApplicationContainer._(
      dependencies: dependencies,
      controllers: controllers,
      audioHandler: audioHandler,
    );
  }
}