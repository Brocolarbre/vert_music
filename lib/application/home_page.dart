import 'package:flutter/material.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';
import 'package:vert_music/features/favorites/presentation/favorites_controller.dart';
import 'package:vert_music/features/favorites/presentation/favorites_page.dart';
import 'package:vert_music/features/favorites/presentation/favorites_page_controller.dart';
import 'package:vert_music/features/folders/presentation/folders_page.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/playlists/presentation/playlists_page.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/settings/presentation/settings_page.dart';
import 'package:vert_music/features/dynamic_playlists/presentation/dynamic_playlists_page.dart';
import 'package:vert_music/features/tags/domain/tag_repository.dart';
import 'package:vert_music/features/tags/presentation/tags_page.dart';
import 'package:vert_music/features/tags/presentation/tags_page_controller.dart';
import 'package:vert_music/features/tracks/presentation/tracks_page.dart';
import 'package:vert_music/localization/localization.g.dart';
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
              Text(
                'Vert Music',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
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
              create: (context) => FavoritesPageController(
                  favoritesController: context.read<FavoritesController>(),
                  loadBatchSize: context.read<SettingsController>().settings.loadBatchSize,
                  loaderService: context.read<LoaderService>(),
                  metadataRepository: context.read<MetadataRepository>(),
                  trackSortingRepository: context.read<TrackSortingRepository>(),
                  libraryRepository: context.read<LibraryRepository>(),
                )..initialize(),
              child: FavoritesPage(),
            ),
          ],
        ),
      ),
    );
  }
}