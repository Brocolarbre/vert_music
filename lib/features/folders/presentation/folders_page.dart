import 'package:flutter/material.dart';
import 'package:music_player/core/platform/music_directory_provider/music_directory_provider.dart';
import 'package:music_player/features/browser/domain/track_browser_mode.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/settings/domain/collection_list_item_type.dart';
import 'package:music_player/features/browser/presentation/track_browser.dart';
import 'package:music_player/features/player/presentation/overlay/player_context_extension.dart';
import 'package:provider/provider.dart';

class FoldersPage extends StatefulWidget {
  const FoldersPage({super.key});

  @override
  State<FoldersPage> createState() => _FoldersPageState();
}

class _FoldersPageState extends State<FoldersPage> with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    final collectionListItemType = context.select<SettingsController, CollectionListItemType>(
      (controller) => controller.settings.collectionListItemType,
    );

    return SafeArea(
      child: TrackBrowser(
        path: context.read<MusicDirectoryProvider>().getMusicDirectory(),
        mode: TrackBrowserMode.folders,
        onTrackTap: (track, tracks) async => await context.openTrackPlayer(tracks, initialTrackPath: track.path),
        collectionListItemType: collectionListItemType,
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}