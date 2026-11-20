import 'package:flutter/material.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/tag_playlists/domain/tag_filter.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/tags/domain/tag.dart';
import 'package:music_player/features/browser/presentation/pagination/track_batch_loader.dart';

class TagFilteringController extends ChangeNotifier {
  final LoaderService loaderService;
  final SettingsController settingsController;

  final Set<String> allTrackPaths;
  final Map<String, Set<Tag>> tracksTags;

  TrackBatchLoader? _batchLoader;

  bool _disposed = false;

  TagFilteringController({
    required this.loaderService,
    required this.settingsController,
    required Set<String> trackPaths,
    required Map<String, Set<Tag>> tracksTags,
  }) :
    allTrackPaths = Set.unmodifiable(trackPaths),
    tracksTags = Map.unmodifiable(tracksTags.map((path, tags) => MapEntry(path, Set<Tag>.unmodifiable(tags))));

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
      final tags = tracksTags[path] ?? <Tag>{};

      return filter.matches(tags.map((tag) => tag.name));
    }).toList()..sort();

    final loader = TrackBatchLoader(
      tracksToLoad: matchingPaths,
      batchSize: settingsController.settings.loadBatchSize,
      loaderService: loaderService,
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