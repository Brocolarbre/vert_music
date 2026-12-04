import 'package:vert_music/application/dependency_container.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/favorites/presentation/favorites_controller.dart';
import 'package:vert_music/features/player/presentation/controllers/player_overlay_controller.dart';
import 'package:vert_music/features/player/presentation/controllers/player_controller.dart';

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
    final favoritesController = FavoritesController(dependencies.favoriteRepository, dependencies.libraryRepository);
    final playerOverlayController = PlayerOverlayController();
    final playerController = PlayerController(dependencies.playerService, favoritesController, dependencies.loaderService);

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