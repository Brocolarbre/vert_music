import 'package:flutter/material.dart';
import 'package:music_player/features/browser/domain/track_browser_mode.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/settings/domain/collection_list_item_type.dart';
import 'package:music_player/features/browser/presentation/track_browser.dart';
import 'package:music_player/features/player/presentation/player_context_extension.dart';
import 'package:music_player/core/utils/files.dart';
import 'package:provider/provider.dart';

class FoldersPage extends StatelessWidget {
  const FoldersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final collectionListItemType = context.select<SettingsController, CollectionListItemType>(
      (controller) => controller.settings.collectionListItemType,
    );

    return SafeArea(
      child: TrackBrowser(
        path: ApplicationFiles.musicDirectory,
        mode: TrackBrowserMode.folders,
        onTrackTap: (track, tracks) => context.openTrackPlayer(tracks),
        collectionListItemType: collectionListItemType,
      ),
    );
  }
}