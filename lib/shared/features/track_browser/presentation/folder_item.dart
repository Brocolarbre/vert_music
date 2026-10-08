import 'package:flutter/material.dart';
import 'package:music_player/core/track_repository/domain/track_directory.dart';
import 'package:path/path.dart';

class FolderItem extends StatelessWidget {
  final TrackDirectory trackDirectory;
  final VoidCallback onTap;

  const FolderItem({
    super.key,
    required this.trackDirectory,
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 1.0,
            child: Card(
              color: Color.from(alpha: 1.0, red: 0.89, green: 0.89, blue: 0.898),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22.0),
              ),
              child: Center(
                child: Icon(
                  Icons.music_note_rounded,
                  size: 64.0,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 4.0),
          Center(
            child: Column(
              children: [
                Text(
                  basename(trackDirectory.path),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${trackDirectory.tracks.length} tracks',
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}