import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_player/domain/track_list.dart';
import 'package:music_player/shared/features/track_player/presentation/player_overlay_controller.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
import 'package:provider/provider.dart';

extension TrackPlayerContextExtension on BuildContext {
  void openTrackPlayer(TrackList tracks) {
    final player = read<TrackPlayerController>();
    final overlay = read<PlayerOverlayController>();

    player.setTrackList(tracks);
    player.play();

    overlay.expand();
  }
}