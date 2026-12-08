import 'package:flutter/material.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/browser/presentation/item/track_menu_action.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/presentation/collection/track_list_view.dart';
import 'package:vert_music/features/browser/presentation/search/search_page.dart';
import 'package:vert_music/features/browser/presentation/search/search_page_controller.dart';
import 'package:vert_music/features/player/domain/track_list.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/localization/localization.g.dart';
import 'package:provider/provider.dart';

class TrackListSection extends StatelessWidget {
  final Set<String> trackPaths;
  final List<Track> tracks;

  final bool showSearchButton;
  final bool isSelectionEnabled;
  final bool isReorderEnabled;
  final Set<String> selectedTrackPaths;
  final String? playingTrack;
  
  final Function(Track track, TrackList tracks)? onTrackTap;
  final ValueChanged<Track>? onTrackLongPress;
  final ValueChanged<String>? onSelectionChanged;
  final double? bottomOffset;
  final TrackMenuBuilder? menuBuilder;

  final List<TrackSorting> availableSortings;
  final TrackSorting sorting;
  final ValueChanged<TrackSorting>? onSortingChanged;

  final void Function(int oldIndex, int newIndex)? onReorder;

  const TrackListSection({
    super.key,
    required this.trackPaths,
    required this.tracks,
    this.showSearchButton = true,
    this.isSelectionEnabled = false,
    this.isReorderEnabled = false,
    this.selectedTrackPaths = const {},
    this.playingTrack,
    this.onTrackTap,
    this.onTrackLongPress,
    this.onSelectionChanged,
    this.bottomOffset,
    this.menuBuilder,
    this.availableSortings = const [
      TrackSorting.alphabeticalAscending,
      TrackSorting.alphabeticalDescending,
      TrackSorting.durationAscending,
      TrackSorting.durationDescending,
    ],
    this.sorting = TrackSorting.alphabeticalAscending,
    this.onSortingChanged,
    this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = Translations.of(context);

    final sortingLabels = {
      TrackSorting.alphabeticalAscending: t.sortingAlphabeticalAscending,
      TrackSorting.alphabeticalDescending: t.sortingAlphabeticalDescending,
      TrackSorting.durationAscending: t.sortingDurationAscending,
      TrackSorting.durationDescending: t.sortingDurationDescending,
      TrackSorting.custom: t.sortingCustom,
    };

    return SliverMainAxisGroup(
      slivers: [
        if (tracks.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                left: ApplicationDimensions.spacingMedium,
                right: ApplicationDimensions.spacingSmall,
                bottom: ApplicationDimensions.spacingSmall,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t.tracks,
                    style: theme.textTheme.headlineSmall,
                  ),
                  Row(
                    children: [
                      if (showSearchButton)
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ChangeNotifierProvider(
                                  create: (_) => SearchPageController(
                                    trackPaths: trackPaths,
                                    loaderService: context.read<LoaderService>(),
                                    metadataRepository: context.read<MetadataRepository>(),
                                    trackSortingRepository: context.read<TrackSortingRepository>(),
                                    loadBatchSize: context.read<SettingsController>().settings.loadBatchSize,
                                  ),
                                  child: const SearchPage(),
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.search),
                        ),
                      if (onSortingChanged != null)
                        PopupMenuButton<TrackSorting>(
                          initialValue: sorting,
                          onSelected: onSortingChanged,
                          icon: Icon(
                            switch (sorting) {
                              TrackSorting.alphabeticalAscending || TrackSorting.alphabeticalDescending => Icons.sort_by_alpha,
                              TrackSorting.durationAscending || TrackSorting.durationDescending => Icons.timer,
                              TrackSorting.custom => Icons.swap_vert,
                            },
                          ),
                          itemBuilder: (context) => [
                            for (final option in availableSortings)
                              _sortingItem(option, sortingLabels[option]!),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        TrackListView(
          tracks: tracks,
          queuePaths: trackPaths,
          isSelectionEnabled: isSelectionEnabled,
          isReorderEnabled: isReorderEnabled,
          selectedTrackPaths: selectedTrackPaths,
          playingTrack: playingTrack,
          onTrackTap: onTrackTap,
          onTrackLongPress: onTrackLongPress,
          onSelectionChanged: onSelectionChanged,
          onReorder: onReorder,
          bottomOffset: bottomOffset,
          menuBuilder: menuBuilder,
        ),
      ],
    );
  }

  PopupMenuItem<TrackSorting> _sortingItem(TrackSorting trackSorting, String label) {
    return PopupMenuItem(
      value: trackSorting,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (trackSorting == sorting)
            const Icon(Icons.check, size: ApplicationDimensions.iconSmall),
        ],
      ),
    );
  }
}