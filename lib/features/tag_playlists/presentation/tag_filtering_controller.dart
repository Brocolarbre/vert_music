import 'package:flutter/material.dart';
import 'package:music_player/core/settings/application/settings_service_controller.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_filter.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/track_batch_loader.dart';

class TagFilteringController extends ChangeNotifier {
  final TrackLoader trackLoader;
  final SettingsServiceController settingsServiceController;

  final Set<String> allTrackPaths;
  final Map<String, Set<TrackTag>> tracksTags;

  TrackBatchLoader? _batchLoader;

  bool _disposed = false;

  TagFilteringController({
    required this.trackLoader,
    required this.settingsServiceController,
    required Set<String> trackPaths,
    required Map<String, Set<TrackTag>> tracksTags,
  }) :
    allTrackPaths = Set.unmodifiable(trackPaths),
    tracksTags = Map.unmodifiable(tracksTags.map((path, tags) => MapEntry(path, Set<TrackTag>.unmodifiable(tags))));

  List<Track> get tracks => _batchLoader?.tracks ?? const [];
  List<String> get matchingPaths => _batchLoader?.tracksToLoad ?? const [];
  bool get isLoading => _batchLoader?.isLoading ?? false;
  bool get hasMore => _batchLoader?.hasMore ?? false;
  Object? get error => _batchLoader?.error;

  @override
  void dispose() {
    _disposed = true;
    _replaceBatchLoader(null);
    super.dispose();
  }

  Future<void> applyFilter(TagFilter filter) async {
    if (_disposed) return;

    final matchingPaths = allTrackPaths.where((path) {
      final tags = tracksTags[path] ?? <TrackTag>{};

      return filter.matches(tags.map((tag) => tag.name));
    }).toList()..sort();

    final loader = TrackBatchLoader(
      tracksToLoad: matchingPaths,
      batchSize: settingsServiceController.settings.loadBatchSize,
      trackLoader: trackLoader,
    );

    _replaceBatchLoader(loader);

    notifyListeners();

    await loader.loadNextBatch();
  }

  Future<void> loadNextBatch() async {
    if (_disposed || !hasMore || isLoading) return;

    await _batchLoader?.loadNextBatch();
  }

  void _onBatchLoaderChanged() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _replaceBatchLoader(TrackBatchLoader? loader) {
    final previous = _batchLoader;

    previous?.removeListener(_onBatchLoaderChanged);
    _batchLoader = loader;

    previous?.dispose();

    loader?.addListener(_onBatchLoaderChanged);
  }
}