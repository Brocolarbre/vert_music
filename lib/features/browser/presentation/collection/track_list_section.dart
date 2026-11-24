import 'package:flutter/material.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/browser/presentation/item/track_menu_action.dart';
import 'package:music_player/features/browser/domain/track_sorting.dart';
import 'package:music_player/features/browser/presentation/collection/track_list_view.dart';
import 'package:music_player/features/browser/presentation/search_page.dart';
import 'package:music_player/features/browser/presentation/controllers/search_page_controller.dart';
import 'package:music_player/features/player/domain/track_list.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/localization/localization.g.dart';
import 'package:provider/provider.dart';

class TrackListSection extends StatefulWidget {
  final Set<String> trackPaths;
  final List<Track> tracks;

  final bool isSelectionEnabled;
  final Set<String> selectedTrackPaths;
  
  final Function(Track track, TrackList tracks)? onTrackTap;
  final ValueChanged<String>? onSelectionChanged;
  final TrackMenuBuilder? menuBuilder;
  final TrackSorting initialSorting;

  const TrackListSection({
    super.key,
    required this.trackPaths,
    required this.tracks,
    this.isSelectionEnabled = false,
    this.selectedTrackPaths = const {},
    this.onTrackTap,
    this.onSelectionChanged,
    this.menuBuilder,
    this.initialSorting = TrackSorting.alphabeticalAscending,
  });

  @override
  State<TrackListSection> createState() => _TrackListSectionState();
}

class _TrackListSectionState extends State<TrackListSection> {
  late TrackSorting _sorting;
  late List<Track> _sortedTracks;

  @override
  void initState() {
    super.initState();

    _sorting = widget.initialSorting;
    
    _updateSortedTracks();
  }

  @override
  void didUpdateWidget(covariant TrackListSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialSorting != widget.initialSorting) {
      _sorting = widget.initialSorting;
      _updateSortedTracks();
    } else if (oldWidget.tracks != widget.tracks) {
      _updateSortedTracks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = Translations.of(context);

    return SliverMainAxisGroup(
      slivers: [
        if (_sortedTracks.isNotEmpty)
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
                                  trackPaths: widget.trackPaths,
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
                      PopupMenuButton<TrackSorting>(
                        initialValue: _sorting,
                        onSelected: (sorting) {
                          setState(() {
                            _sorting = sorting;
                            _updateSortedTracks();
                          });
                        },
                        icon: Icon(
                          switch (_sorting) {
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
          tracks: _sortedTracks,
          isSelectionEnabled: widget.isSelectionEnabled,
          selectedTrackPaths: widget.selectedTrackPaths,
          onTrackTap: widget.onTrackTap,
          onSelectionChanged: widget.onSelectionChanged,
          menuBuilder: widget.menuBuilder,
        ),
      ],
    );
  }

  PopupMenuItem<TrackSorting> _sortingItem(TrackSorting sorting, String label) {
    return PopupMenuItem(
      value: sorting,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (_sorting == sorting)
            const Icon(Icons.check, size: ApplicationDimensions.iconSmall),
        ],
      ),
    );
  }

  void _updateSortedTracks() {
    _sortedTracks = TrackSorter.sortTracks(widget.tracks, _sorting);
  }
}