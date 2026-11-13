import 'package:flutter/material.dart';
import 'package:music_player/application/dependencies.dart';
import 'package:music_player/application/main_shell.dart';
import 'package:music_player/core/playlists_repository/domain/playlists_repository.dart';
import 'package:music_player/core/settings/application/settings_service_controller.dart';
import 'package:music_player/core/settings/domain/settings_service.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlists_repository.dart';
import 'package:music_player/core/track_favorites/application/track_favorites_controller.dart';
import 'package:music_player/core/track_favorites/domain/track_favorites_service.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata_service.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';
import 'package:music_player/shared/features/track_player/presentation/player_overlay_controller.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
import 'package:music_player/theme/application_theme.dart';
import 'package:provider/provider.dart';

class Application extends StatelessWidget {
  final ApplicationDependencies dependencies;

  const Application({ super.key, required this.dependencies });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<TrackRepository>.value(value: dependencies.trackRepository),
        Provider<TrackMetadataService>.value(value: dependencies.trackMetadataService),
        Provider<PlaylistsRepository>.value(value: dependencies.playlistsRepository),
        Provider<TrackTagsService>.value(value: dependencies.trackTagsService),
        Provider<TrackFavoritesService>.value(value: dependencies.trackFavoritesService),
        Provider<TagPlaylistsRepository>.value(value: dependencies.tagPlaylistsService),
        Provider<TrackLoader>.value(value: dependencies.trackLoader),
        Provider<SettingsService>.value(value: dependencies.settingsService),
        ChangeNotifierProvider(create: (context) => SettingsServiceController(context.read<SettingsService>())..loadSettings()),
        ChangeNotifierProvider(create: (context) => TrackFavoritesController(context.read<TrackFavoritesService>())..initialize()),
        ChangeNotifierProvider(create: (context) => PlayerOverlayController()),
        ChangeNotifierProvider(create: (context) => TrackPlayerController(dependencies.trackPlayerService, context.read<TrackFavoritesController>())),
      ],
      child: Selector<SettingsServiceController, ThemeMode>(
        selector: (context, controller) => controller.settings.themeMode,
        builder: (context, themeMode, child) {
          return MaterialApp(
            title: 'Music Player',
            theme: ApplicationTheme.light,
            darkTheme: ApplicationTheme.dark,
            themeMode: themeMode,
            home: const MainShell(),
          );
        },
      ),
    );
  }
}