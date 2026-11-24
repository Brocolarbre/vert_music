import 'package:flutter/material.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/player/presentation/playback_controls.dart';
import 'package:music_player/features/player/presentation/controllers/player_controller.dart';
import 'package:music_player/core/theme/colors.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/localization/localization.g.dart';
import 'package:provider/provider.dart';

class MiniPlayerContent extends StatelessWidget {
  const MiniPlayerContent({super.key});

  @override
  Widget build(BuildContext context) {
    final currentTrack = context.select<PlayerController, Track?>(
      (player) => player.currentTrack,
    );

    if (currentTrack == null) {
      return const SizedBox.shrink();
    }

    final isPlaying = context.select<PlayerController, bool>(
      (player) => player.isPlaying,
    );

    final t = Translations.of(context);
    final playerController = context.read<PlayerController>();

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingMedium),
        child: Row(
          children: [
            SizedBox(
              width: ApplicationDimensions.iconMedium,
              height: ApplicationDimensions.iconMedium,
            ),
            const SizedBox(width: ApplicationDimensions.spacingSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    currentTrack.metadata.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ApplicationColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    currentTrack.metadata.artist ?? t.unknownArtist,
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
              onPreviousTrack: playerController.playPreviousTrack,
              onPlayPause: isPlaying ? playerController.pause : playerController.play,
              onNextTrack: playerController.playNextTrack,
              isPlaying: playerController.isPlaying,
              iconSize: ApplicationDimensions.iconMedium,
            ),
            IconButton(
              onPressed: playerController.stop,
              icon: Icon(Icons.close),
              color: ApplicationColors.white.withValues(alpha: ApplicationColors.opacityMedium),
            ),
          ],
        ),
      ),
    );
  }
}