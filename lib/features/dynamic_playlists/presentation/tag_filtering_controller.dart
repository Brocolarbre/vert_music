import 'package:flutter/material.dart';
import 'package:music_player/features/browser/presentation/pagination/paged_track_list_controller.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/dynamic_playlists/domain/tag_filter.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/tags/domain/tag.dart';

class TagFilteringController extends ChangeNotifier {
  late final PagedTrackListController pagedTrackListController;
  
  final Set<String> allTrackPaths;
  final Map<String, Set<Tag>> tracksTags;

  bool _disposed = false;

  TagFilteringController({
    required LoaderService loaderService,
    required SettingsController settingsController,
    required Set<String> trackPaths,
    required Map<String, Set<Tag>> tracksTags,
  }) :
    allTrackPaths = Set.unmodifiable(trackPaths),
    tracksTags = Map.unmodifiable(tracksTags.map((path, tags) => MapEntry(path, Set<Tag>.unmodifiable(tags)))) {
      pagedTrackListController = PagedTrackListController(
      loaderService: loaderService,
      batchSize: settingsController.settings.loadBatchSize,
    );

    pagedTrackListController.addListener(_onPagedTrackListChanged);
  }

  List<Track> get tracks => pagedTrackListController.tracks;
  List<String> get matchingPaths => pagedTrackListController.trackPaths;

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

  void _onPagedTrackListChanged() {
    if (_disposed) return;
    notifyListeners();
  }
}