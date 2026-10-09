import 'package:flutter/material.dart';
import 'package:music_player/core/track_repository/domain/track_directory.dart';
import 'package:music_player/shared/features/track_browser/presentation/folder_card_widget.dart';
import 'package:music_player/shared/features/track_browser/presentation/folder_description_widget.dart';
import 'package:path/path.dart';

class FolderListItem extends StatelessWidget {
  final TrackDirectory trackDirectory;
  final VoidCallback onTap;

  const FolderListItem({
    super.key,
    required this.trackDirectory,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              FolderCardWidget(),
              SizedBox(width: 4.0),
              Center(
                child: FolderDescriptionWidget(
                  title: basename(trackDirectory.path),
                  trackCount: trackDirectory.tracks.length,
                ),
              ),
            ],
          ),
          Icon(Icons.keyboard_arrow_right), // arrow_forward_ios
        ],
      ),
    );
  }
}
