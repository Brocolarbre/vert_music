import 'package:flutter/material.dart';
import 'package:music_player/core/settings/application/settings_service_controller.dart';
import 'package:music_player/core/settings/domain/collection_list_item_type.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser_controller.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_context_extension.dart';
import 'package:music_player/utils/storage/application_files.dart';
import 'package:provider/provider.dart';

class FoldersPage extends StatelessWidget {
  const FoldersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final collectionListItemType = context.select<SettingsServiceController, CollectionListItemType>(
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