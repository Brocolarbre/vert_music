import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_player/presentation/track_artwork.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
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
      
          return Material(
            color: Colors.grey.shade900,
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TrackPlayer(track: track),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: TrackArtwork(
                        track: player.trackList.getCurrentTrack().path,
                        size: 32.0,
                      ),
                    ),
                    const SizedBox(width: 12.0),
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
                    Row(
                      children: [
                        IconButton(
                          padding: EdgeInsets.all(0.0),
                          iconSize: 48.0,
                          icon: Icon(Icons.skip_previous),
                          onPressed: () {
                            player.previousTrack();
                          },
                        ),
                        IconButton(
                          padding: EdgeInsets.all(0.0),
                          iconSize: 48.0,
                          icon: Icon(player.isPlaying ? Icons.pause : Icons.play_arrow),
                          onPressed: () {
                            player.isPlaying ? player.pause() : player.play();
                          },
                        ),
                        IconButton(
                          padding: EdgeInsets.all(0.0),
                          iconSize: 48.0,
                          icon: Icon(Icons.skip_next),
                          onPressed: () {
                            player.nextTrack();
                          },
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () {
                        player.stop();
                      },
                      icon: Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}