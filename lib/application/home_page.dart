import 'package:flutter/material.dart';
import 'package:music_player/features/favorites/presentation/favorites_controller.dart';
import 'package:music_player/features/favorites/presentation/favorites_page.dart';
import 'package:music_player/features/favorites/presentation/favorites_page_controller.dart';
import 'package:music_player/features/folders/presentation/folders_page.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/playlists/presentation/playlists_page.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/settings/presentation/settings_page.dart';
import 'package:music_player/features/dynamic_playlists/presentation/dynamic_playlists_page.dart';
import 'package:music_player/features/tags/domain/tag_repository.dart';
import 'package:music_player/features/tags/presentation/tags_page.dart';
import 'package:music_player/features/tags/presentation/tags_page_controller.dart';
import 'package:music_player/features/tracks/presentation/tracks_page.dart';
import 'package:music_player/localization/localization.g.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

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
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(
                      builder: (_) => SettingsPage(),
                    ),
                  );
                },
                icon: Icon(Icons.settings),
              ),
            ],
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: t.folders),
              Tab(text: t.tracks),
              Tab(text: t.playlists),
              Tab(text: t.dynamicPlaylists),
              Tab(text: t.tags),
              Tab(text: t.favorites),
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
            DynamicPlaylistsPage(),
            ChangeNotifierProvider(
              create: (context) => TagsPageController(tagRepository: context.read<TagRepository>()),
              child: TagsPage(),
            ),
            ChangeNotifierProvider(
              create: (context) => FavoritesPageController(favoritesController: context.read<FavoritesController>(), settingsController: context.read<SettingsController>(), loaderService: context.read<LoaderService>())..initialize(),
              child: FavoritesPage(),
            ),
          ],
        ),
      ),
    );
  }
}