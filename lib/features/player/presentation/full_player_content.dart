import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';
import 'package:vert_music/features/favorites/presentation/favorites_controller.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/player/presentation/animated_background.dart';
import 'package:vert_music/features/player/presentation/playback_controls.dart';
import 'package:vert_music/features/player/presentation/controllers/player_controller.dart';
import 'package:vert_music/features/player/presentation/playback_progress.dart';
import 'package:vert_music/features/tags/presentation/edit_track_tags_page.dart';
import 'package:vert_music/core/theme/colors.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/localization/localization.g.dart';
import 'package:provider/provider.dart';

class FullPlayerContent extends StatelessWidget {
  static const double artworkSize = 200.0;

  final VoidCallback onCollapse;
  final bool backgroundAnimationEnabled;

  const FullPlayerContent({
    super.key,
    required this.onCollapse,
    this.backgroundAnimationEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final currentTrack = context.select<PlayerController, Track?>(
      (player) => player.currentTrack,
    );

    if (currentTrack == null) {
      return const SizedBox.shrink();
    }

    final isFavorite = context.select<FavoritesController, bool>(
      (controller) => controller.isFavorite(currentTrack.path),
    );

    final isPlaying = context.select<PlayerController, bool>(
      (player) => player.isPlaying,
    );

    final t = Translations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final playerController = context.read<PlayerController>();

    return AnimatedBackground(
      enabled: backgroundAnimationEnabled,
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
                    padding: EdgeInsets.zero,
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
                        onPressed: playerController.toggleFavorite,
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
                  SizedBox(
                    width: artworkSize,
                    height: artworkSize,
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
                          currentTrack.metadata.artist ?? t.unknownArtist,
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
                    const PlaybackProgress(),
                    SizedBox(height: ApplicationDimensions.spacingMedium),
                    PlaybackControls(
                      onPreviousTrack: playerController.playPreviousTrack,
                      onPlayPause: isPlaying ? playerController.pause : playerController.play,
                      onNextTrack: playerController.playNextTrack,
                      isPlaying: isPlaying,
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