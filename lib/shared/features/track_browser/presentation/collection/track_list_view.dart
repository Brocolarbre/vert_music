import 'package:flutter/material.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/track_item.dart';
import 'package:music_player/shared/features/track_player/domain/track_list.dart';
import 'package:music_player/shared/features/track_tags/presentation/edit_track_tags_page.dart';

class TrackListView extends StatelessWidget {
  final List<Track> tracks;
  final Function(Track track, TrackList tracks)? onTrackTap;
  final bool isSelectionEnabled;
  final Set<String> selectedTrackPaths;
  final ValueChanged<String>? onSelectionChanged;
  final bool showHeading;

  const TrackListView({
    super.key,
    required this.tracks,
    this.onTrackTap,
    this.isSelectionEnabled = false,
    this.selectedTrackPaths = const {},
    this.onSelectionChanged,
    this.showHeading = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SliverMainAxisGroup(
      slivers: [
        if (showHeading && tracks.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 16.0,
                bottom: 8.0,
              ),
              child: Text(
                'Tracks',
                style: theme.textTheme.headlineSmall,
              ),
            ),
          ),
        SliverList(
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
                onEditTags: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => EditTrackTagsPage(track: track),
                    )
                  );
                },
              );
            },
            childCount: tracks.length,
          ),
        ),
      ],
    );
  }
}