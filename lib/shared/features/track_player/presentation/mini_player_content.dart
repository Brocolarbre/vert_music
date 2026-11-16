import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_player/presentation/playback_controls.dart';
import 'package:music_player/shared/features/track_player/presentation/track_artwork.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
import 'package:music_player/theme/tokens/application_colors.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:provider/provider.dart';

class MiniPlayerContent extends StatelessWidget {
  const MiniPlayerContent({super.key});

  @override
  Widget build(BuildContext context) {
    /*return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child:*/return Consumer<TrackPlayerController>(
        builder: (context, player, child) {
          if (player.trackList.currentTrack == -1) {
            return const SizedBox.shrink();
          }
      
          final track = player.trackList.getCurrentTrack();
      
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingMedium),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(ApplicationDimensions.radiusSmall),
                    child: Hero(
                      //tag: 'track-artwork-${track.path}',
                      tag: '2',
                      child: TrackArtwork(
                        track: track.path,
                        size: ApplicationDimensions.iconMedium,
                      ),
                    ),
                  ),
                  const SizedBox(width: ApplicationDimensions.spacingSmall),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          track.metadata.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ApplicationColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          track.metadata.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ApplicationColors.white.withValues(alpha: ApplicationColors.opacityStrong),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PlaybackControls(
                    onPreviousTrack: player.previousTrack,
                    onPlayPause: player.isPlaying ? player.pause : player.play,
                    onNextTrack: player.nextTrack,
                    isPlaying: player.isPlaying,
                    iconSize: ApplicationDimensions.iconMedium,
                  ),
                  IconButton(
                    onPressed: player.stop,
                    icon: Icon(Icons.close),
                    color: ApplicationColors.white.withValues(alpha: ApplicationColors.opacityMedium),
                  ),
                ],
              ),
            ),
          );
        },
      //),
    );
  }
}