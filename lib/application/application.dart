import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:music_player/application/controller_container.dart';
import 'package:music_player/application/dependency_container.dart';
import 'package:music_player/application/shell.dart';
import 'package:music_player/core/platform/music_directory_provider/music_directory_provider.dart';
import 'package:music_player/core/theme/theme.dart';
import 'package:music_player/features/favorites/domain/favorite_repository.dart';
import 'package:music_player/features/library/library/domain/library_repository.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/library/metadata/domain/metadata_repository.dart';
import 'package:music_player/features/library/permission/domain/permission_service.dart';
import 'package:music_player/features/playlists/domain/playlist_repository.dart';
import 'package:music_player/features/settings/domain/settings_repository.dart';
import 'package:music_player/features/settings/domain/theme_mode.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/settings/presentation/theme_mode_extension.dart';
import 'package:music_player/features/dynamic_playlists/domain/dynamic_playlist_repository.dart';
import 'package:music_player/features/tags/domain/tag_repository.dart';
import 'package:music_player/localization/localization.g.dart';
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