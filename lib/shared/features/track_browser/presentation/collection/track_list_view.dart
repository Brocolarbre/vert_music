import 'package:flutter/material.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/track_menu_action.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/track_item.dart';
import 'package:music_player/shared/features/track_player/domain/track_list.dart';

class TrackListView extends StatelessWidget {
  final List<Track> tracks;

  final bool isSelectionEnabled;
  final Set<String> selectedTrackPaths;

  final Function(Track track, TrackList tracks)? onTrackTap;
  final ValueChanged<String>? onSelectionChanged;
  final TrackMenuBuilder? menuBuilder;

  const TrackListView({
    super.key,
    required this.tracks,
    this.isSelectionEnabled = false,
    this.selectedTrackPaths = const {},
    this.onTrackTap,
    this.onSelectionChanged,
    this.menuBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final track = tracks[index];

          return TrackItem(
            track: track,
            isSelected: isSelectionEnabled && selectedTrackPaths.contains(track.path),
            onSelectionToggle: isSelectionEnabled
              ? () => onSelectionChanged?.call(track.path)
              : null,
            onTap: () {
              onTrackTap?.call(
                track,
                TrackList(tracks, index),
              );
            },
            menuActions: menuBuilder?.call(track) ?? const [],
          );
        },
        childCount: tracks.length,
      ),
    );
  }
}