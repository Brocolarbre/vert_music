import 'package:flutter/material.dart';
import 'package:music_player/features/browser/domain/track_browser_mode.dart';
import 'package:music_player/features/browser/presentation/track_browser.dart';
import 'package:music_player/features/player/presentation/player_context_extension.dart';
import 'package:music_player/core/utils/files.dart';

class TracksPage extends StatelessWidget {
  const TracksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: TrackBrowser(
        path: ApplicationFiles.musicDirectory,
        mode: TrackBrowserMode.tracks,
        onTrackTap: (track, tracks) => context.openTrackPlayer(tracks),
      ),
    );
  }
}