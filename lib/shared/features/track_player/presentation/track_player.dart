import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';
import 'package:music_player/core/track_favorites/application/track_favorites_controller.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/shared/features/track_player/presentation/animated_radial_background.dart';
import 'package:music_player/shared/features/track_player/presentation/playback_controls.dart';
import 'package:music_player/shared/features/track_player/presentation/swipeable_track_artwork.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
import 'package:music_player/shared/features/track_player/presentation/track_progress.dart';
import 'package:music_player/shared/features/track_tags/presentation/edit_track_tags_page.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:provider/provider.dart';

class TrackPlayer extends StatefulWidget {
  final Track track;

  const TrackPlayer({
    super.key,
    required this.track
  });

  @override
  State<TrackPlayer> createState() => _TrackPlayerState();
}

class _TrackPlayerState extends State<TrackPlayer> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = context.watch<TrackPlayerController>();
    Track currentTrack = state.trackList.getCurrentTrack();
    Track previousTrack = state.trackList.getPreviousTrack();
    Track nextTrack = state.trackList.getNextTrack();

    final isFavorite = context.select<TrackFavoritesController, bool>(
      (controller) => controller.isFavorite(currentTrack.path),
    );

    return Scaffold(
      body: AnimatedRadialBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      padding: EdgeInsets.all(0.0),
                      iconSize: ApplicationDimensions.iconLarge,
                      icon: const Icon(Icons.keyboard_arrow_down),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => state.toggleFavorite(),
                          icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_outline),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => EditTrackTagsPage(track: currentTrack),
                              ),
                            );
                          },
                          icon: const Icon(Icons.tag),
                        ),
                        IconButton(
                          onPressed: () {
                            
                          },
                          icon: const Icon(Icons.bar_chart),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: ApplicationDimensions.spacingExtraLarge),
                Column(
                  children: [
                    SwipeableTrackArtwork(
                      track: currentTrack.path,
                      previousTrack: previousTrack.path,
                      nextTrack: nextTrack.path,
                      onNext: () => state.nextTrack(),
                      onPrevious: () => state.previousTrack(),
                    ),
                    SizedBox(height: ApplicationDimensions.spacingLarge),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingMedium),
                      child: Column(
                        children: [
                          /*AnimatedTrackTitle(
                            title: currentTrack.metadata.title,
                            style: textTheme.headlineSmall,
                            speed: 40,
                          ),*/
                          SizedBox(
                            height: ApplicationDimensions.spacingExtraLarge,
                            child: Marquee(
                              text: currentTrack.metadata.title,
                              style: textTheme.headlineSmall,
                              blankSpace: ApplicationDimensions.spacingExtraLarge,
                              velocity: 35.0,
                              startAfter: const Duration(milliseconds: 500),
                            ),
                          ),
                          SizedBox(height: ApplicationDimensions.spacingExtraSmall),
                          Text(
                            currentTrack.metadata.artist,
                            style: textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingMedium),
                  child: Column(
                    children: [
                      const TrackProgress(),
                      SizedBox(height: ApplicationDimensions.spacingMedium),
                      PlaybackControls(
                        onPreviousTrack: () => state.previousTrack(),
                        onPlayPause: () => state.isPlaying ? state.pause() : state.play(),
                        onNextTrack: () => state.nextTrack(),
                        isPlaying: state.isPlaying,
                        iconSize: ApplicationDimensions.iconLarge,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: ApplicationDimensions.spacingExtraLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }
}