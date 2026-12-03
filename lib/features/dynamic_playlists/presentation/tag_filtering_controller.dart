import 'package:flutter/material.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';
import 'package:vert_music/features/browser/domain/track_sorting_storage.dart';
import 'package:vert_music/features/browser/presentation/pagination/paged_track_list_controller.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/dynamic_playlists/domain/tag_filter.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/tags/domain/tag.dart';

class TagFilteringController extends ChangeNotifier {
  late final PagedTrackListController pagedTrackListController;
  
  final Set<String> allTrackPaths;
  final Map<String, Set<Tag>> tracksTags;

  bool _disposed = false;

  TagFilteringController({
    required LoaderService loaderService,
    required MetadataRepository metadataRepository,
    required TrackSortingRepository trackSortingRepository,
    required SettingsController settingsController,
    required Set<String> trackPaths,
    required Map<String, Set<Tag>> tracksTags,
  }) :
    allTrackPaths = Set.unmodifiable(trackPaths),
    tracksTags = Map.unmodifiable(tracksTags.map((path, tags) => MapEntry(path, Set<Tag>.unmodifiable(tags)))) {
      pagedTrackListController = PagedTrackListController(
      loaderService: loaderService,
      metadataRepository: metadataRepository,
      sortingStorage: TrackSortingStorage.screen(trackSortingRepository, 'dynamic_playlists'),
      sorting: TrackSorting.alphabeticalAscending,
      batchSize: settingsController.settings.loadBatchSize,
    );

    pagedTrackListController.addListener(_onPagedTrackListChanged);
  }

  List<Track> get tracks => pagedTrackListController.tracks;
  List<String> get matchingPaths => pagedTrackListController.trackPaths;
  TrackSorting get sorting => pagedTrackListController.sorting;

  @override
  void dispose() {
    _disposed = true;

    pagedTrackListController.removeListener(_onPagedTrackListChanged);
    pagedTrackListController.dispose();

    super.dispose();
  }

  Future<void> applyFilter(TagFilter filter) async {
    if (_disposed) return;

    final matchingPaths = allTrackPaths.where((path) {
      final tags = tracksTags[path] ?? <Tag>{};

      return filter.matches(tags.map((tag) => tag.name));
    });

    await pagedTrackListController.load(matchingPaths);
  }

  Future<void> setSorting(TrackSorting sorting) => pagedTrackListController.setSorting(sorting);

  void _onPagedTrackListChanged() {
    if (_disposed) return;
    notifyListeners();
  }
}