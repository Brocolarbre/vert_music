import 'package:flutter/material.dart';
import 'package:music_player/features/browser/presentation/item/edit_track_tags_menu_action.dart';
import 'package:music_player/features/browser/presentation/pagination/paged_track_list_view.dart';
import 'package:music_player/features/favorites/presentation/favorites_page_controller.dart';
import 'package:music_player/features/browser/presentation/item/track_menu_action.dart';
import 'package:music_player/features/browser/presentation/collection/track_list_section.dart';
import 'package:music_player/features/player/presentation/overlay/player_context_extension.dart';
import 'package:music_player/localization/localization.g.dart';
import 'package:provider/provider.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);

    final t = Translations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(t.favorites),
      ),
      body: SafeArea(
        child: Consumer<FavoritesPageController>(
          builder: (context, controller, _) {
            return PagedTrackListView(
              controller: controller.pagedTrackListController,
              builder: (context) {
                final pagedTrackListController = controller.pagedTrackListController;

                return TrackListSection(
                  trackPaths: pagedTrackListController.trackPaths.toSet(),
                  tracks: pagedTrackListController.tracks,
                  onTrackTap: (track, tracks) async => await context.openTrackPlayer(tracks, initialTrackPath: track.path),
                  menuBuilder: (track) => [
                    EditTrackTagsMenuAction.build(context: context, track: track),
                    TrackMenuAction(
                      label: t.removeFromFavorites,
                      icon: Icons.favorite,
                      onSelected: () {
                        controller.favoritesController.setFavorite(track.path, false);
                      },
                    ),
                  ],
                );
              },
              emptyMessage: t.favoritesEmpty,
              retryButtonText: t.retry,
            );
          },
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}