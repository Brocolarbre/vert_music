import 'package:flutter/material.dart';
import 'package:music_player/theme/tokens/application_colors.dart';

class PlaybackControls extends StatelessWidget {
  final VoidCallback onPreviousTrack;
  final VoidCallback onPlayPause;
  final VoidCallback onNextTrack;
  final bool isPlaying;
  final double iconSize;

  const PlaybackControls({
    super.key,
    required this.onPreviousTrack,
    required this.onPlayPause,
    required this.onNextTrack,
    required this.isPlaying,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        IconButton(
          padding: EdgeInsets.all(0.0),
          iconSize: iconSize,
          icon: const Icon(Icons.skip_previous_rounded),
          onPressed: onPreviousTrack,
          color: ApplicationColors.white,
        ),
        IconButton(
          padding: EdgeInsets.all(0.0),
          iconSize: iconSize,
          icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
          onPressed: onPlayPause,
          color: ApplicationColors.white,
        ),
        IconButton(
          padding: EdgeInsets.all(0.0),
          iconSize: iconSize,
          icon: const Icon(Icons.skip_next_rounded),
          onPressed: onNextTrack,
          color: ApplicationColors.white,
        ),
      ],
    );
  }
}