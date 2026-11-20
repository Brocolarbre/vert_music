import 'package:flutter/material.dart';
import 'package:music_player/features/favorites/presentation/favorites_page_controller.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/track_menu_action.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_list_section.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_context_extension.dart';
import 'package:music_player/shared/features/track_tags/presentation/edit_track_tags_page.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:provider/provider.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
      ),
      body: SafeArea(
        child: Consumer<FavoritesPageController>(
          builder: (context, controller, _) {
            final loader = controller.loader;

            if (controller.isInitializing) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
            if (controller.error != null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Could not load favorites: ${controller.error}'),
                    const SizedBox(height: ApplicationDimensions.spacingSmall),
                    FilledButton(
                      onPressed: controller.refresh,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            if (loader == null || loader.tracksToLoad.isEmpty) {
              return const Center(
                child: Text('No favorite tracks found.'),
              );
            }
            return CustomScrollView(
              controller: controller.pagination.scrollController,
              slivers: [
                TrackListSection(
                  trackPaths: loader.tracksToLoad.toSet(),
                  tracks: loader.tracks,
                  onTrackTap: (track, tracks) => context.openTrackPlayer(tracks),
                  menuBuilder: (track) => [
                    TrackMenuAction(
                      label: 'Edit tags',
                      icon: Icons.edit,
                      onSelected: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => EditTrackTagsPage(track: track),
                          ),
                        );
                      },
                    ),
                    TrackMenuAction(
                      label: 'Remove from favorites',
                      icon: Icons.favorite,
                      onSelected: () {
                        controller.favoritesController.setFavorite(track.path, false);
                      },
                    ),
                  ],
                ),
                if (loader.error != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
                      child: Column(
                        children: [
                          Text(
                            'Could not load tracks: ${loader.error}',
                          ),
                          const SizedBox(height: ApplicationDimensions.spacingSmall),
                          FilledButton(
                            onPressed: controller.loadNextBatch,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (loader.isLoading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(ApplicationDimensions.spacingMedium),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  )
                else if (loader.tracks.isEmpty && !loader.hasMore)
                  const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(ApplicationDimensions.spacingLarge),
                        child: Text(
                          'No favorite tracks could be loaded.',
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}