import 'package:flutter/material.dart';
import 'package:music_player/features/player/domain/track_list.dart';
import 'package:music_player/features/player/presentation/controllers/player_overlay_controller.dart';
import 'package:music_player/features/player/presentation/controllers/player_controller.dart';
import 'package:provider/provider.dart';

extension PlayerContextExtension on BuildContext {
  Future<void> openTrackPlayer(TrackList tracks, {required String initialTrackPath, bool expand = false}) async {
    final player = read<PlayerController>();
    final overlay = read<PlayerOverlayController>();

    await player.setTrackList(tracks, initialTrackPath: initialTrackPath);
    await player.play();

    if (expand) {
      overlay.expand();
    }
  }
}