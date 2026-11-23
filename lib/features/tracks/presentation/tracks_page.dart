import 'package:flutter/material.dart';
import 'package:music_player/core/platform/music_directory_provider/music_directory_provider.dart';
import 'package:music_player/features/browser/domain/track_browser_mode.dart';
import 'package:music_player/features/browser/presentation/track_browser.dart';
import 'package:music_player/features/player/presentation/overlay/player_context_extension.dart';
import 'package:provider/provider.dart';

class TracksPage extends StatefulWidget {
  const TracksPage({super.key});

  @override
  State<TracksPage> createState() => _TracksPageState();
}

class _TracksPageState extends State<TracksPage> with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return SafeArea(
      child: TrackBrowser(
        path: context.read<MusicDirectoryProvider>().getMusicDirectory(),
        mode: TrackBrowserMode.tracks,
        onTrackTap: (track, tracks) async => await context.openTrackPlayer(tracks, initialTrackPath: track.path),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}