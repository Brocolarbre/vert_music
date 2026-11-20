import 'package:flutter/material.dart';
import 'package:music_player/features/player/domain/track_list.dart';
import 'package:music_player/features/player/presentation/player_overlay_controller.dart';
import 'package:music_player/features/player/presentation/player_controller.dart';
import 'package:provider/provider.dart';

extension PlayerContextExtension on BuildContext {
  void openTrackPlayer(TrackList tracks) {
    final player = read<PlayerController>();
    final overlay = read<PlayerOverlayController>();

    player.setTrackList(tracks);
    player.play();

    overlay.expand();
  }
}