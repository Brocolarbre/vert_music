import 'package:flutter/material.dart';
import 'package:music_player/application/controllers.dart';
import 'package:music_player/application/services.dart';
import 'package:music_player/application/main_shell.dart';
import 'package:music_player/core/permission_service/domain/permission_service.dart';
import 'package:music_player/core/playlists_repository/domain/playlists_repository.dart';
import 'package:music_player/core/settings/application/settings_service_controller.dart';
import 'package:music_player/core/settings/domain/settings_service.dart';
import 'package:music_player/core/settings/domain/application_theme_mode.dart';
import 'package:music_player/core/settings/presentation/application_theme_mode_extension.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlists_repository.dart';
import 'package:music_player/core/track_favorites/domain/track_favorites_service.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata_service.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';
import 'package:music_player/theme/application_theme.dart';
import 'package:provider/provider.dart';

class Application extends StatelessWidget {
  final ApplicationServices services;
  final ApplicationControllers controllers;

  const Application({
    super.key,
    required this.services,
    required this.controllers,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<TrackRepository>.value(value: services.trackRepository),
        Provider<TrackMetadataService>.value(value: services.trackMetadataService),
        Provider<PlaylistsRepository>.value(value: services.playlistsRepository),
        Provider<TrackTagsService>.value(value: services.trackTagsService),
        Provider<TrackFavoritesService>.value(value: services.trackFavoritesService),
        Provider<TagPlaylistsRepository>.value(value: services.tagPlaylistsService),
        Provider<TrackLoader>.value(value: services.trackLoader),
        Provider<SettingsService>.value(value: services.settingsService),
        Provider<PermissionService>.value(value: services.permissionService),
        ChangeNotifierProvider.value(value: controllers.trackPlayerController),
        ChangeNotifierProvider(create: (context) => controllers.settingsServiceController),
        ChangeNotifierProvider(create: (context) => controllers.trackFavoritesController),
        ChangeNotifierProvider(create: (context) => controllers.playerOverlayController),
      ],
      child: Selector<SettingsServiceController, ApplicationThemeMode>(
        selector: (context, controller) => controller.settings.themeMode,
        builder: (context, themeMode, child) {
          return MaterialApp(
            title: 'Music Player',
            theme: ApplicationTheme.light,
            darkTheme: ApplicationTheme.dark,
            themeMode: themeMode.toThemeMode(),
            home: const MainShell(),
          );
        },
      ),
    );
  }
}