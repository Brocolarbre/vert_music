import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_player/presentation/playback_controls.dart';
import 'package:music_player/shared/features/track_player/presentation/track_artwork.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:provider/provider.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Consumer<TrackPlayerController>(
        builder: (context, player, child) {
          if (player.trackList.currentTrack == -1 || player.isFullPlayerOpen) {
            return const SizedBox.shrink();
          }
      
          final track = player.trackList.getCurrentTrack();
      
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingExtraSmall),
            child: Material(
              //color: Colors.transparent,
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(ApplicationDimensions.radiusLarge),
              child: InkWell(
                borderRadius: BorderRadius.circular(ApplicationDimensions.radiusLarge),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TrackPlayer(track: track),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(ApplicationDimensions.spacingSmall),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(ApplicationDimensions.radiusSmall),
                        child: TrackArtwork(
                          track: player.trackList.getCurrentTrack().path,
                          size: ApplicationDimensions.iconMedium,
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
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              track.metadata.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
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
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}