import 'package:music_player/application/controllers.dart';
import 'package:music_player/application/services.dart';
import 'package:music_player/shared/features/track_player/presentation/track_audio_handler.dart';
import 'package:music_player/utils/storage/application_directories.dart';

class ApplicationDependencies {
  final ApplicationServices services;
  final ApplicationControllers controllers;
  final TrackAudioHandler audioHandler;

  ApplicationDependencies._({
    required this.services,
    required this.controllers,
    required this.audioHandler,
  });

  static Future<ApplicationDependencies> initialize() async {
    final directories = await ApplicationDirectories.load();
    final services = ApplicationServices.create(directories);
    final controllers = await ApplicationControllers.create(services);
    final audioHandler = await TrackAudioHandler.initialize(controllers.trackPlayerController, services.trackMetadataService);

    return ApplicationDependencies._(
      services: services,
      controllers: controllers,
      audioHandler: audioHandler,
    );
  }
}