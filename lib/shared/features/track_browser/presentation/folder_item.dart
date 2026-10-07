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
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Expanded(
            child: Card(
              child: Center(
                child: Image.asset('assets/images/music_notes.png', width: 200, height: 200),
              ),
            ),
          ),
          Center(
            child: Column(
              children: [
                Text(
                  basename(trackDirectory.path),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${trackDirectory.directories.length} items',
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