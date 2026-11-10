import 'package:flutter/material.dart';
import 'package:music_player/application/dependencies.dart';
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
import 'package:music_player/features/favorites/presentation/favorites_page.dart';
import 'package:music_player/features/favorites/presentation/favorites_page_controller.dart';
import 'package:music_player/features/folders/presentation/folders_page.dart';
import 'package:music_player/features/playlists/presentation/playlists_page.dart';
import 'package:music_player/features/settings/presentation/settings_page.dart';
import 'package:music_player/features/tag_playlists/presentation/tag_playlists_page.dart';
import 'package:music_player/features/tags/presentation/tags_page.dart';
import 'package:music_player/features/tags/presentation/tags_page_controller.dart';
import 'package:music_player/features/tracks/presentation/tracks_page.dart';
import 'package:music_player/shared/features/track_player/presentation/mini_player.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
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
        ChangeNotifierProvider(create: (context) => TrackPlayerController(trackPlayerService: dependencies.trackPlayerService, trackFavoritesController: context.read<TrackFavoritesController>())),
      ],
      child: MaterialApp(
        title: 'Music Player',
        theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightBlue)),
        home: const HomePage(),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({ super.key });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Music player'),
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SettingsPage(),
                    ),
                  );
                },
                icon: Icon(Icons.settings),
              ),
            ],
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Folders'),
              Tab(text: 'Tracks'),
              Tab(text: 'Playlists'),
              Tab(text: 'Tag playlists'),
              Tab(text: 'Tags'),
              Tab(text: 'Favorites'),
            ],
            isScrollable: true,
            tabAlignment: TabAlignment.center,
          ),
        ),
        body: TabBarView(
          children: [
            FoldersPage(),
            TracksPage(),
            PlaylistsPage(),
            TagPlaylistsPage(),
            ChangeNotifierProvider(
              create: (context) => TagsPageController(tagsService: context.read<TrackTagsService>()),
              child: TagsPage(),
            ),
            ChangeNotifierProvider(
              create: (context) => FavoritesPageController(favoritesController: context.read<TrackFavoritesController>(), settingsServiceController: context.read<SettingsServiceController>(), trackLoader: context.read<TrackLoader>())..initialize(),
              child: FavoritesPage(),
            ),
          ],
        ),
        bottomNavigationBar: const MiniPlayer(),
      ),
    );
  }
}