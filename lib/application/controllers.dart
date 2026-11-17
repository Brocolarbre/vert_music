import 'package:music_player/application/services.dart';
import 'package:music_player/core/settings/application/settings_service_controller.dart';
import 'package:music_player/core/track_favorites/application/track_favorites_controller.dart';
import 'package:music_player/shared/features/track_player/presentation/player_overlay_controller.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';

class ApplicationControllers {
  final SettingsServiceController settingsServiceController;
  final TrackFavoritesController trackFavoritesController;
  final PlayerOverlayController playerOverlayController;
  final TrackPlayerController trackPlayerController;

  ApplicationControllers({
    required this.settingsServiceController,
    required this.trackFavoritesController,
    required this.playerOverlayController,
    required this.trackPlayerController,
  });

  static Future<ApplicationControllers> create(ApplicationServices services) async {
    final settingsServiceController = SettingsServiceController(services.settingsService);
    final trackFavoritesController = TrackFavoritesController(services.trackFavoritesService);
    final playerOverlayController = PlayerOverlayController();
    final trackPlayerController = TrackPlayerController(services.trackPlayerService, trackFavoritesController);

    await settingsServiceController.loadSettings();
    await trackFavoritesController.initialize();

    return ApplicationControllers(
      settingsServiceController: settingsServiceController,
      trackFavoritesController: trackFavoritesController,
      playerOverlayController: playerOverlayController,
      trackPlayerController: trackPlayerController,
    );
  }
}