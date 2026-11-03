import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser_controller.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
import 'package:music_player/utils/constants/application_paths.dart';
import 'package:provider/provider.dart';

class FoldersPage extends StatelessWidget {
  const FoldersPage({ super.key });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: TrackBrowser(
        path: ApplicationPaths.musicDirectoryPath,
        mode: TrackBrowserMode.folders,
        onTrackTap: (track, tracks) {
          final player = context.read<TrackPlayerController>();
      
          player.setTrackList(tracks);
          player.play();
      
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => TrackPlayer(track: track),
            ),
          );
        }
      ),
    );
  }
}