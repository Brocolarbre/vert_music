import 'package:flutter/material.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/features/browser/presentation/item/edit_track_tags_menu_action.dart';
import 'package:vert_music/features/browser/presentation/pagination/paged_track_list_view.dart';
import 'package:vert_music/features/favorites/presentation/favorites_page_controller.dart';
import 'package:vert_music/features/browser/presentation/item/track_menu_action.dart';
import 'package:vert_music/features/browser/presentation/collection/track_list_section.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/player/presentation/controllers/player_controller.dart';
import 'package:vert_music/features/player/presentation/controllers/player_overlay_controller.dart';
import 'package:vert_music/features/player/presentation/overlay/player_context_extension.dart';
import 'package:vert_music/localization/localization.g.dart';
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

    final playerOverlayController = context.watch<PlayerOverlayController>();
    final t = Translations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(t.favorites),
      ),
      body: SafeArea(
        child: Consumer<FavoritesPageController>(
          builder: (context, controller, _) {
            final currentTrack = context.select<PlayerController, Track?>(
              (player) => player.currentTrack,
            );
            
            return PagedTrackListView(
              controller: controller.pagedTrackListController,
              builder: (context) {
                final pagedTrackListController = controller.pagedTrackListController;

                return TrackListSection(
                  trackPaths: pagedTrackListController.trackPaths.toSet(),
                  tracks: pagedTrackListController.tracks,
                  playingTrack: currentTrack?.path,
                  bottomOffset: playerOverlayController.isVisible ? ApplicationDimensions.miniPlayerOverlayHeight : null,
                  onTrackTap: (track, tracks) async => await context.openTrackPlayer(tracks, initialTrackPath: track.path),
                  menuBuilder: (track) => [
                    EditTrackTagsMenuAction.build(context: context, track: track),
                    TrackMenuAction(
                      label: t.removeFromFavorites,
                      icon: Icons.favorite,
                      onSelected: () async {
                        await controller.favoritesController.setFavorite(track.path, false);
                      },
                    ),
                  ],
                  sorting: pagedTrackListController.sorting,
                  onSortingChanged: pagedTrackListController.setSorting,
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