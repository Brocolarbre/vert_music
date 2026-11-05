import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser_controller.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_context_extension.dart';
import 'package:music_player/utils/storage/application_files.dart';

class FoldersPage extends StatelessWidget {
  const FoldersPage({ super.key });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: TrackBrowser(
        path: ApplicationFiles.musicDirectory,
        mode: TrackBrowserMode.folders,
        onTrackTap: context.openTrackPlayer,
      ),
    );
  }
}