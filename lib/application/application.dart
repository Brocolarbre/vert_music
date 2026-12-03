import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:vert_music/application/controller_container.dart';
import 'package:vert_music/application/dependency_container.dart';
import 'package:vert_music/application/shell.dart';
import 'package:vert_music/core/platform/music_directory_provider/music_directory_provider.dart';
import 'package:vert_music/core/theme/theme.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';
import 'package:vert_music/features/favorites/domain/favorite_repository.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/library/permission/domain/permission_service.dart';
import 'package:vert_music/features/playlists/domain/playlist_repository.dart';
import 'package:vert_music/features/settings/domain/settings_repository.dart';
import 'package:vert_music/features/settings/domain/theme_mode.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/settings/presentation/theme_mode_extension.dart';
import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist_repository.dart';
import 'package:vert_music/features/tags/domain/tag_repository.dart';
import 'package:vert_music/localization/localization.g.dart';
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
        Provider<FavoriteRepository>.value(value: dependencies.favoriteRepository),
        Provider<TagRepository>.value(value: dependencies.tagRepository),
        Provider<DynamicPlaylistRepository>.value(value: dependencies.dynamicPlaylistRepository),
        Provider<TrackSortingRepository>.value(value: dependencies.trackSortingRepository),
        Provider<SettingsRepository>.value(value: dependencies.settingsRepository),
        Provider<LoaderService>.value(value: dependencies.loaderService),
        Provider<PermissionService>.value(value: dependencies.permissionService),
        ChangeNotifierProvider.value(value: controllers.playerController),
        ChangeNotifierProvider.value(value: controllers.settingsController),
        ChangeNotifierProvider.value(value: controllers.favoritesController),
        ChangeNotifierProvider.value(value: controllers.playerOverlayController),
        Provider<MusicDirectoryProvider>.value(value: dependencies.musicDirectoryProvider),
      ],
      child: Selector<SettingsController, ApplicationThemeMode>(
        selector: (context, controller) => controller.settings.themeMode,
        builder: (context, themeMode, child) {
          return MaterialApp(
            locale: TranslationProvider.of(context).flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            title: 'Vert Music',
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