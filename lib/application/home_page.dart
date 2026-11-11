import 'package:flutter/material.dart';
import 'package:music_player/core/settings/application/settings_service_controller.dart';
import 'package:music_player/core/track_favorites/application/track_favorites_controller.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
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
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({ super.key });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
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