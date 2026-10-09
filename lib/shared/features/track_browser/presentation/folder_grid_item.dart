import 'package:flutter/material.dart';
import 'package:music_player/core/track_repository/domain/track_directory.dart';
import 'package:music_player/shared/features/track_browser/presentation/folder_card_widget.dart';
import 'package:music_player/shared/features/track_browser/presentation/folder_description_widget.dart';
import 'package:path/path.dart';

class FolderGridItem extends StatelessWidget {
  final TrackDirectory trackDirectory;
  final VoidCallback onTap;

  const FolderGridItem({
    super.key,
    required this.trackDirectory,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100.0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FolderCardWidget(),
            SizedBox(height: 4.0),
            SizedBox(
              width: 100.0,
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: FolderDescriptionWidget(
                  title: basename(trackDirectory.path),
                  trackCount: trackDirectory.tracks.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
