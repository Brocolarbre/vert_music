import 'package:flutter/material.dart';
import 'package:music_player/application/controller_container.dart';
import 'package:music_player/application/dependency_container.dart';
import 'package:music_player/application/shell.dart';
import 'package:music_player/features/library/permission/domain/permission_service.dart';
import 'package:music_player/features/playlists/domain/playlist_repository.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/settings/domain/settings_repository.dart';
import 'package:music_player/features/settings/domain/theme_mode.dart';
import 'package:music_player/features/settings/presentation/theme_mode_extension.dart';
import 'package:music_player/features/tag_playlists/domain/tag_playlist_repository.dart';
import 'package:music_player/features/favorites/domain/favorite_repository.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/library/metadata/domain/metadata_repository.dart';
import 'package:music_player/features/library/library/domain/library_repository.dart';
import 'package:music_player/features/tags/domain/tag_repository.dart';
import 'package:music_player/core/theme/theme.dart';
import 'package:provider/provider.dart';

class Application extends StatelessWidget {
  final DependencyContainer dependencies;
  final ControllerContainer controllers;

  const Application({
    super.key,
    required this.dependencies,
    required this.controllers,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<LibraryRepository>.value(value: dependencies.libraryRepository),
        Provider<MetadataRepository>.value(value: dependencies.metadataRepository),
        Provider<PlaylistRepository>.value(value: dependencies.playlistRepository),
        Provider<TagRepository>.value(value: dependencies.tagRepository),
        Provider<FavoriteRepository>.value(value: dependencies.favoriteRepository),
        Provider<TagPlaylistRepository>.value(value: dependencies.tagPlaylistRepository),
        Provider<LoaderService>.value(value: dependencies.loaderService),
        Provider<SettingsRepository>.value(value: dependencies.settingsRepository),
        Provider<PermissionService>.value(value: dependencies.permissionService),
        ChangeNotifierProvider.value(value: controllers.playerController),
        ChangeNotifierProvider(create: (context) => controllers.settingsController),
        ChangeNotifierProvider(create: (context) => controllers.favoritesController),
        ChangeNotifierProvider(create: (context) => controllers.playerOverlayController),
      ],
      child: Selector<SettingsController, ApplicationThemeMode>(
        selector: (context, controller) => controller.settings.themeMode,
        builder: (context, themeMode, child) {
          return MaterialApp(
            title: 'Music Player',
            theme: ApplicationTheme.light,
            darkTheme: ApplicationTheme.dark,
            themeMode: themeMode.toThemeMode(),
            home: const Shell(),
          );
        },
      ),
    );
  }
}