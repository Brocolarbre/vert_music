import 'package:music_player/application/dependency_container.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/favorites/presentation/favorites_controller.dart';
import 'package:music_player/features/player/presentation/controllers/player_overlay_controller.dart';
import 'package:music_player/features/player/presentation/controllers/player_controller.dart';

class ControllerContainer {
  final SettingsController settingsController;
  final FavoritesController favoritesController;
  final PlayerOverlayController playerOverlayController;
  final PlayerController playerController;

  ControllerContainer({
    required this.settingsController,
    required this.favoritesController,
    required this.playerOverlayController,
    required this.playerController,
  });

  static Future<ControllerContainer> create(DependencyContainer dependencies) async {
    final settingsController = SettingsController(dependencies.settingsRepository);
    final favoritesController = FavoritesController(dependencies.favoriteRepository);
    final playerOverlayController = PlayerOverlayController();
    final playerController = PlayerController(dependencies.playerService, favoritesController);

    await settingsController.loadSettings();
    await favoritesController.initialize();

    return ControllerContainer(
      settingsController: settingsController,
      favoritesController: favoritesController,
      playerOverlayController: playerOverlayController,
      playerController: playerController,
    );
  }
}