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
import 'package:music_player/theme/tokens/application_colors.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:provider/provider.dart';

class FullPlayerContent extends StatelessWidget {
  final VoidCallback onCollapse;

  const FullPlayerContent({
    super.key,
    required this.onCollapse,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = context.watch<TrackPlayerController>();

    if (!state.trackList.hasCurrentTrack) {
      return const SizedBox.shrink();
    }

    Track currentTrack = state.trackList.getCurrentTrack();
    Track previousTrack = state.trackList.getPreviousTrack();
    Track nextTrack = state.trackList.getNextTrack();

    final isFavorite = context.select<TrackFavoritesController, bool>(
      (controller) => controller.isFavorite(currentTrack.path),
    );

    return AnimatedRadialBackground(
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
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      color: ApplicationColors.black,
                    ),
                    onPressed: onCollapse,
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => state.toggleFavorite(),
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_outline,
                          color: ApplicationColors.black,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => EditTrackTagsPage(track: currentTrack),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.tag,
                          color: ApplicationColors.black,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          
                        },
                        icon: const Icon(
                          Icons.bar_chart,
                          color: ApplicationColors.black,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: ApplicationDimensions.spacingExtraLarge),
              Column(
                children: [
                  Hero(
                    //tag: 'track-artwork-${currentTrack.path}',
                    tag: '1',
                    child: SwipeableTrackArtwork(
                      track: currentTrack.path,
                      previousTrack: previousTrack.path,
                      nextTrack: nextTrack.path,
                      onNext: () => state.nextTrack(),
                      onPrevious: () => state.previousTrack(),
                    ),
                  ),
                  SizedBox(height: ApplicationDimensions.spacingLarge),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingMedium),
                    child: Column(
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final title = currentTrack.metadata.title;
                            final style = textTheme.headlineSmall;

                            final textPainter = TextPainter(
                              text: TextSpan(text: title, style: style),
                              maxLines: 1,
                              textDirection: Directionality.of(context),
                            )..layout();

                            final isTooWide = textPainter.width > constraints.maxWidth;

                            return SizedBox(
                              width: double.infinity,
                              height: ApplicationDimensions.spacingExtraLarge,
                              child: isTooWide
                                ? Marquee(
                                  key: ValueKey(currentTrack.path),
                                  text: title,
                                  style: style,
                                  blankSpace: 128.0,
                                  velocity: 35.0,
                                  startAfter: const Duration(milliseconds: 500),
                                  fadingEdgeStartFraction: 0.05,
                                  fadingEdgeEndFraction: 0.05,
                                )
                                : Center(
                                  child: Text(
                                    title,
                                    style: style,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                            );
                          },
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
    );
  }
}