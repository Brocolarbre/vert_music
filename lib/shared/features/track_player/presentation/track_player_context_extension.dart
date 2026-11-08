import 'package:flutter/material.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/shared/features/track_player/domain/track_list.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
import 'package:provider/provider.dart';

extension TrackPlayerContextExtension on BuildContext {
  void openTrackPlayer(Track track, TrackList tracks) {
    final player = read<TrackPlayerController>();

    player.setTrackList(tracks);
    player.setFullPlayerVisibility(true);
    player.play();

    Navigator.of(this).push(
      MaterialPageRoute(
        builder: (_) => TrackPlayer(track: track),
      ),
    ).then((_) {
      player.setFullPlayerVisibility(false);
    });
  }
}