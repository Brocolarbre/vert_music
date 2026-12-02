import 'package:flutter/material.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/browser/presentation/item/track_menu_action.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/presentation/collection/track_list_view.dart';
import 'package:vert_music/features/browser/presentation/search_page.dart';
import 'package:vert_music/features/browser/presentation/controllers/search_page_controller.dart';
import 'package:vert_music/features/player/domain/track_list.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/localization/localization.g.dart';
import 'package:provider/provider.dart';

class TrackListSection extends StatelessWidget {
  final Set<String> trackPaths;
  final List<Track> tracks;

  final bool isSelectionEnabled;
  final Set<String> selectedTrackPaths;
  
  final Function(Track track, TrackList tracks)? onTrackTap;
  final ValueChanged<String>? onSelectionChanged;
  final TrackMenuBuilder? menuBuilder;

  final TrackSorting sorting;
  final ValueChanged<TrackSorting>? onSortingChanged;

  const TrackListSection({
    super.key,
    required this.trackPaths,
    required this.tracks,
    this.isSelectionEnabled = false,
    this.selectedTrackPaths = const {},
    this.onTrackTap,
    this.onSelectionChanged,
    this.menuBuilder,
    this.sorting = TrackSorting.alphabeticalAscending,
    this.onSortingChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = Translations.of(context);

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
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ChangeNotifierProvider(
                                create: (_) => SearchPageController(
                                  trackPaths: trackPaths,
                                  loaderService: context.read<LoaderService>(),
                                  settingsController: context.read<SettingsController>(),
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
                            },
                          ),
                          itemBuilder: (context) => [
                            _sortingItem(TrackSorting.alphabeticalAscending, t.sortingAlphabeticalAscending),
                            _sortingItem(TrackSorting.alphabeticalDescending, t.sortingAlphabeticalDescending),
                            _sortingItem(TrackSorting.durationAscending, t.sortingDurationAscending),
                            _sortingItem(TrackSorting.durationDescending, t.sortingDurationDescending),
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
          isSelectionEnabled: isSelectionEnabled,
          selectedTrackPaths: selectedTrackPaths,
          onTrackTap: onTrackTap,
          onSelectionChanged: onSelectionChanged,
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