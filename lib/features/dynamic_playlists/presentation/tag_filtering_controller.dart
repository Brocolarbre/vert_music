import 'package:flutter/foundation.dart';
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
  
  Set<String> _allTrackPaths;
  Map<String, Set<Tag>> _tracksTags;
  TagFilter? _filter;

  bool _disposed = false;

  TagFilteringController({
    required LoaderService loaderService,
    required MetadataRepository metadataRepository,
    required TrackSortingRepository trackSortingRepository,
    required SettingsController settingsController,
    required Set<String> trackPaths,
    required Map<String, Set<Tag>> tracksTags,
  }) : _allTrackPaths = Set.unmodifiable(trackPaths),
       _tracksTags = _freeze(tracksTags) {
    pagedTrackListController = PagedTrackListController(
      loaderService: loaderService,
      metadataRepository: metadataRepository,
      sortingStorage: TrackSortingStorage.screen(trackSortingRepository, 'dynamic_playlists'),
      sorting: TrackSorting.alphabeticalAscending,
      batchSize: settingsController.settings.loadBatchSize,
    );

    pagedTrackListController.addListener(_onPagedTrackListChanged);
  }

  Set<String> get allTrackPaths => _allTrackPaths;
  Map<String, Set<Tag>> get tracksTags => _tracksTags;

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

  Future<void> setSorting(TrackSorting sorting) => pagedTrackListController.setSorting(sorting);

  Future<void> applyFilter(TagFilter filter) async {
    if (_disposed) return;

    _filter = filter;

    await pagedTrackListController.load(_matchingPaths(filter));
  }
  
  Future<void> updateLibrary({
    required Set<String> trackPaths,
    required Map<String, Set<Tag>> tracksTags,
    Set<String> modified = const {},
  }) async {
    if (_disposed) return;

    _allTrackPaths = Set.unmodifiable(trackPaths);
    _tracksTags = _freeze(tracksTags);

    final filter = _filter;
    if (filter == null) return;

    final matching = _matchingPaths(filter).toSet();
    final displayed = pagedTrackListController.trackPaths.toSet();

    if (setEquals(matching, displayed) && !modified.any(matching.contains)) return;

    await pagedTrackListController.load(matching);
  }

  Iterable<String> _matchingPaths(TagFilter filter) {
    return _allTrackPaths.where((path) {
      final tags = _tracksTags[path] ?? <Tag>{};
      return filter.matches(tags.map((tag) => tag.name));
    });
  }

  static Map<String, Set<Tag>> _freeze(Map<String, Set<Tag>> tracksTags) {
    return Map.unmodifiable(tracksTags.map((path, tags) => MapEntry(path, Set<Tag>.unmodifiable(tags))));
  }

  void _onPagedTrackListChanged() {
    if (_disposed) return;
    notifyListeners();
  }
}