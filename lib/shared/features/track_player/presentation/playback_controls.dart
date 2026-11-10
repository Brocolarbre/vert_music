import 'package:flutter/material.dart';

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
    this.iconSize = 48.0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        IconButton(
          padding: EdgeInsets.all(0.0),
          iconSize: iconSize,
          icon: const Icon(Icons.skip_previous),
          onPressed: onPreviousTrack,
        ),
        IconButton(
          padding: EdgeInsets.all(0.0),
          iconSize: iconSize,
          icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
          onPressed: onPlayPause,
        ),
        IconButton(
          padding: EdgeInsets.all(0.0),
          iconSize: iconSize,
          icon: const Icon(Icons.skip_next),
          onPressed: onNextTrack,
        ),
      ],
    );
  }
}