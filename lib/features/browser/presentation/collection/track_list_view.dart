import 'package:flutter/material.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/browser/presentation/item/track_menu_action.dart';
import 'package:vert_music/features/browser/presentation/item/track_item.dart';
import 'package:vert_music/features/player/domain/track_list.dart';

class TrackListView extends StatelessWidget {
  final List<Track> tracks;
  final Iterable<String>? queuePaths;

  final bool isSelectionEnabled;
  final bool isReorderEnabled;
  final Set<String> selectedTrackPaths;
  final String? playingTrack;

  final Function(Track track, TrackList tracks)? onTrackTap;
  final ValueChanged<Track>? onTrackLongPress;
  final ValueChanged<String>? onSelectionChanged;
  final double? bottomOffset;
  final TrackMenuBuilder? menuBuilder;

  final void Function(int oldIndex, int newIndex)? onReorder;

  const TrackListView({
    super.key,
    required this.tracks,
    this.queuePaths,
    this.isSelectionEnabled = false,
    this.isReorderEnabled = false,
    this.selectedTrackPaths = const {},
    this.playingTrack,
    this.onTrackTap,
    this.onTrackLongPress,
    this.onSelectionChanged,
    this.bottomOffset,
    this.menuBuilder,
    this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    final reorder = onReorder;

    if (reorder != null && isReorderEnabled) {
      return SliverMainAxisGroup(
        slivers: [
          SliverReorderableList(
            itemCount: tracks.length,
            itemBuilder: (context, index) => _buildItem(context, index, reorderable: true),
            onReorderItem: (oldIndex, newIndex) => reorder(oldIndex, newIndex),
            proxyDecorator: (child, index, animation) => Material(
              elevation: 4,
              color: Theme.of(context).colorScheme.surface,
              child: child,
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: bottomOffset),
          ),
        ],
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildItem(context, index),
            childCount: tracks.length,
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(height: bottomOffset),
        ),
      ],
    );
  }

  Widget _buildItem(BuildContext context, int index, {bool reorderable = false}) {
    final track = tracks[index];

    return TrackItem(
      key: ValueKey(track.path),
      track: track,
      onTap: () => onTrackTap?.call(track, TrackList(queuePaths ?? tracks.map((item) => item.path))),
      onLongPress: onTrackLongPress == null ? null : () => onTrackLongPress!(track),
      isSelected: isSelectionEnabled && selectedTrackPaths.contains(track.path),
      isPlaying: playingTrack == track.path,
      onSelectionToggle: isSelectionEnabled ? () => onSelectionChanged?.call(track.path) : null,
      reorderIndex: reorderable ? index : null,
      menuActions: menuBuilder?.call(track) ?? const [],
    );
  }
}